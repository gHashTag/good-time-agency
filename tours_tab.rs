#[component]
fn ToursTab() -> Element {
    let telegram_id = use_telegram_id_or_admin();
    let init_data = use_signal(use_telegram_init_data);
    let mut cache: Signal<Vec<Tour>> = use_signal(Vec::new);
    let mut loading = use_signal(|| true);
    let mut reload = use_signal(|| 0u32);
    let toasts: Signal<Vec<ToastItem>> = use_signal(Vec::new);
    let mut search_query = use_signal(String::new);

    // Form fields for tour creation/editing
    let mut title = use_signal(String::new);
    let mut title_en = use_signal(String::new);
    let mut title_he = use_signal(String::new);
    let mut description = use_signal(String::new);
    let mut description_en = use_signal(String::new);
    let mut description_he = use_signal(String::new);
    let mut slug = use_signal(String::new);
    let mut duration = use_signal(String::new);
    let mut price = use_signal(String::new);
    let mut image_url = use_signal(String::new);
    let mut photos: Signal<Vec<String>> = use_signal(Vec::new);
    let mut is_active = use_signal(|| true);
    let mut editing_id: Signal<Option<String>> = use_signal(|| None);
    let mut delete_target_id: Signal<Option<String>> = use_signal(|| None);
    let mut submitting = use_signal(|| false);

    // Handle API headers for admin requests
    fn admin_tour_headers(init: String, telegram_id: i64) -> Vec<(&'static str, String)> {
        vec![
            ("X-Telegram-Init-Data", init),
            ("X-Admin-Token", admin_token()),
            ("X-Admin-Telegram-Id", telegram_id.to_string()),
        ]
    }

    // Clear form when cancelling or creating new tour
    let clear_form = use_callback(move |()| {
        title.set(String::new());
        title_en.set(String::new());
        title_he.set(String::new());
        description.set(String::new());
        description_en.set(String::new());
        description_he.set(String::new());
        slug.set(String::new());
        duration.set(String::new());
        price.set(String::new());
        image_url.set(String::new());
        photos.set(Vec::new());
        is_active.set(true);
        editing_id.set(None);
    });

    // Load tours from API using use_resource
    let _ = use_resource(move || {
        let _ = reload.read();
        let init = init_data.read().clone();
        async move {
            let url = format!("{}/api/admin/tours", api_base_url());
            if let Ok(resp) = HTTP_CLIENT
                .clone()
                .get(&url)
                .headers(admin_tour_headers(init, telegram_id))
                .send()
                .await
            {
                if let Ok(data) = resp.json::<serde_json::Value>().await {
                    let tours = data
                        .get("tours")
                        .and_then(|v| v.as_array())
                        .map(|arr| {
                            arr.iter()
                                .filter_map(|v| serde_json::from_value(v.clone()).ok())
                                .collect::<Vec<Tour>>()
                        })
                        .unwrap_or_default();
                    cache.set(tours);
                }
            }
            loading.set(false);
            Some(())
        }
    });

    // Handle tour creation/update
    let create_or_update = move |_| {
        if title.read().trim().is_empty() || description.read().trim().is_empty() {
            push_toast(
                toasts,
                "Название и описание обязательны".into(),
                ToastKind::Error,
            );
            return;
        }

        if slug.read().trim().is_empty() || slug.read().len() > 100 {
            push_toast(toasts, "Slug обязателен (max 100 символов)".into(), ToastKind::Error);
            return;
        }

        submitting.set(true);
        let init = init_data.read().clone();
        let id_opt = editing_id.read().clone().filter(|id| !id.is_empty());
        
        // Snapshot form values for optimistic cache update
        let title_clone = title.read().clone();
        let title_en_clone = title_en.read().clone();
        let title_he_clone = title_he.read().clone();
        let description_clone = description.read().clone();
        let description_en_clone = description_en.read().clone();
        let description_he_clone = description_he.read().clone();
        let slug_clone = slug.read().clone();
        let duration_clone = duration.read().clone();
        let price_clone = price.read().clone();
        let image_url_clone = image_url.read().clone();
        let photos_clone = photos.read().clone();
        let is_active_clone = *is_active.read();

        let body = json!({
            "slug": slug.read().trim(),
            "title": title.read().clone(),
            "title_en": if title_en.read().trim().is_empty() { serde_json::Value::Null } else { title_en.read().clone().into() },
            "title_he": if title_he.read().trim().is_empty() { serde_json::Value::Null } else { title_he.read().clone().into() },
            "description": description.read().clone(),
            "description_en": if description_en.read().trim().is_empty() { serde_json::Value::Null } else { description_en.read().clone().into() },
            "description_he": if description_he.read().trim().is_empty() { serde_json::Value::Null } else { description_he.read().clone().into() },
            "duration": duration.read().parse::<i32>().ok().map(|d| d.max(1).min(30)),
            "price": price.read().parse::<f64>().ok().filter(|v| *v >= 0.0),
            "image_url": if image_url.read().trim().is_empty() { serde_json::Value::Null } else { image_url.read().clone().into() },
            "photos": serde_json::Value::Array(photos.read().iter().map(|s| serde_json::Value::String(s.clone())).collect()),
            "is_active": is_active_clone,
        });

        spawn(async move {
            let res = if let Some(ref id) = id_opt {
                let url = format!("{}/api/admin/tours/{}", api_base_url(), urlencoding::encode(id));
                HTTP_CLIENT
                    .clone()
                    .put(&url)
                    .headers(admin_tour_headers(init, telegram_id))
                    .json(&body)
                    .send()
                    .await
            } else {
                let url = format!("{}/api/admin/tours", api_base_url());
                HTTP_CLIENT
                    .clone()
                    .post(&url)
                    .headers(admin_tour_headers(init, telegram_id))
                    .json(&body)
                    .send()
                    .await
            };
            submitting.set(false);
            match res {
                Ok(r) if r.status().is_success() => {
                    let is_create = id_opt.is_none();
                    let returned_id = if is_create {
                        r.json::<serde_json::Value>()
                            .await
                            .ok()
                            .and_then(|v| v.get("id").and_then(|i| i.as_str()).map(String::from))
                    } else {
                        id_opt.clone()
                    };
                    clear_form.call(());
                    // Optimistic refresh: rebuild the cache entry from form values
                    cache.with_mut(|list| {
                        let empty_or_none = |s: &str| {
                            if s.trim().is_empty() {
                                None
                            } else {
                                Some(s.to_string())
                            }
                        };
                        let new_tour = Tour {
                            id: returned_id.unwrap_or_default(),
                            slug: slug_clone,
                            title: title_clone,
                            title_en: empty_or_none(&title_en_clone),
                            title_he: empty_or_none(&title_he_clone),
                            description: description_clone,
                            description_en: empty_or_none(&description_en_clone),
                            description_he: empty_or_none(&description_he_clone),
                            duration: duration_clone.parse::<i32>().unwrap_or(5),
                            price: price_clone.parse::<f64>().ok(),
                            image_url: empty_or_none(&image_url_clone),
                            photos: photos_clone,
                            is_active: is_active_clone,
                        };
                        if let Some(existing) = id_opt {
                            if let Some(idx) = list.iter().position(|t| t.id == existing) {
                                list[idx] = new_tour;
                                return;
                            }
                        }
                        list.push(new_tour);
                    });
                    let next = *reload.read() + 1;
                    reload.set(next);
                    push_toast(toasts, "Сохранено".into(), ToastKind::Success);
                }
                Ok(r) => {
                    let status = r.status().as_u16();
                    let body = r.text().await.unwrap_or_default();
                    let reason = body.trim();
                    let msg = if reason.is_empty() {
                        format!("Ошибка сохранения ({status})")
                    } else {
                        let short: String = reason.chars().take(300).collect();
                        format!("Ошибка сохранения ({status}): {short}")
                    };
                    push_toast(toasts, msg, ToastKind::Error);
                }
                Err(e) => {
                    push_toast(
                        toasts,
                        format!("Сеть недоступна, тур не сохранен: {e}"),
                        ToastKind::Error,
                    );
                }
            }
        });
    };

    // Handle tour deletion
    let confirm_delete = move |_| {
        let id = delete_target_id.read().clone();
        if let Some(id) = id {
            let init = init_data.read().clone();
            delete_target_id.set(None);
            spawn(async move {
                let url = format!(
                    "{}/api/admin/tours/{}",
                    api_base_url(),
                    urlencoding::encode(&id)
                );
                match HTTP_CLIENT
                    .clone()
                    .delete(&url)
                    .headers(admin_tour_headers(init, telegram_id))
                    .send()
                    .await
                {
                    Ok(r) if r.status().is_success() => {
                        let next = *reload.read() + 1;
                        reload.set(next);
                        push_toast(toasts, "Удалено".into(), ToastKind::Success);
                    }
                    _ => {
                        push_toast(toasts, "Ошибка удаления".into(), ToastKind::Error);
                    }
                }
            });
        }
    };

    // Filter tours based on search query
    let filtered: Vec<Tour> = {
        let q = search_query.read().to_lowercase();
        cache
            .read()
            .iter()
            .filter(|t| {
                t.title.to_lowercase().contains(&q)
                    || t.description.to_lowercase().contains(&q)
                    || t.slug.to_lowercase().contains(&q)
                    || t.title_en.as_ref().unwrap_or(&"".to_string()).to_lowercase().contains(&q)
                    || t.title_he.as_ref().unwrap_or(&"".to_string()).to_lowercase().contains(&q)
            })
            .cloned()
            .collect()
    };

    // Handle starting to edit a tour
    let mut start_edit = move |tour: Tour| {
        title.set(tour.title.clone());
        title_en.set(tour.title_en.clone().unwrap_or_default());
        title_he.set(tour.title_he.clone().unwrap_or_default());
        description.set(tour.description.clone());
        description_en.set(tour.description_en.clone().unwrap_or_default());
        description_he.set(tour.description_he.clone().unwrap_or_default());
        slug.set(tour.slug.clone());
        duration.set(tour.duration.to_string());
        price.set(tour.price.map(|v| format!("{}", v)).unwrap_or_default());
        image_url.set(tour.image_url.clone().unwrap_or_default());
        photos.set(tour.photos.clone());
        is_active.set(tour.is_active);
        editing_id.set(Some(tour.id.clone()));
    };

    // Render tours list
    let tour_rows = {
        if filtered.is_empty() {
            rsx! {
                div { class: "admin-empty-enhanced",
                    div { class: "icon", "🗺" }
                    h3 { "Нет туров" }
                    p { "Создайте первый тур — нажмите «➕ Тур»" }
                }
            }
        } else {
            rsx! {
                div { class: "admin-list",
                    {
                        filtered.into_iter().map(move |tour| {
                            let tour_id = tour.id.clone();
                            let tour_clone2 = tour.clone();
                            let price_label = tour.price.map(|p| format!("{:.0} ฿", p)).unwrap_or_else(|| "бесплатно".to_string());
                            let active_cls = if tour.is_active { "admin-badge success" } else { "admin-badge muted" };
                            rsx! {
                                div { key: "{tour_id}", class: "admin-list-item",
                                    div { class: "admin-list-item-main",
                                        div { class: "admin-list-item-title", "{tour.title}" }
                                        div { class: "admin-list-item-sub",
                                            "{tour.slug} • {price_label}"
                                            if let Some(en) = &tour.title_en {
                                                span { style: "margin-left:8px;color:#6699ff;font-size:12px;", "[EN: {en}]" }
                                            }
                                            if let Some(he) = &tour.title_he {
                                                span { style: "margin-left:8px;color:#ff6699;font-size:12px;", "[HE: {he}]" }
                                            }
                                        }
                                    }
                                    div { class: "admin-list-item-actions",
                                        div { class: active_cls, if tour.is_active { "активен" } else { "неактивен" } }
                                        button {
                                            class: "admin-btn secondary admin-btn-sm",
                                            "aria-label": "Редактировать",
                                            onclick: move |_| start_edit(tour_clone2.clone()),
                                            "✎"
                                        }
                                        button {
                                            class: "admin-btn danger admin-btn-sm",
                                            "aria-label": "Удалить",
                                            onclick: move |_| delete_target_id.set(Some(tour_id.clone())),
                                            "🗑"
                                        }
                                    }
                                }
                            }
                        })
                    }
                }
            }
        }
    };

    // Render form modal
    let modal_open = editing_id.read().is_some();

    if let Some((msg, kind)) = take_global_toast() {
        push_toast(toasts, msg, kind);
    }

    rsx! {
        div { class: "admin-page",
            div { class: "admin-section",
                div {
                    h2 { class: "admin-section-title", "🗺 Туры" }
                    p { class: "admin-card-meta", "Управление экскурсиями и турами" }
                }
            }
            div { class: "admin-toolbar",
                div { class: "admin-filter-bar",
                    input {
                        class: "admin-input",
                        r#type: "text",
                        placeholder: "Поиск туров…",
                        value: "{search_query}",
                        oninput: move |evt| search_query.set(evt.value()),
                    }
                }
                button {
                    class: "admin-btn primary admin-btn-sm",
                    onclick: move |_| {
                        clear_form.call(());
                        editing_id.set(Some(String::new()));
                    },
                    "➕ Тур"
                }
            }
            { render_toasts(toasts) }
            if *loading.read() {
                div { class: "admin-list",
                    for _ in 0..3 {
                        div { class: "admin-list-item",
                            div { class: "admin-list-item-main",
                                div { class: "admin-skeleton-title" }
                                div { class: "admin-skeleton-text" }
                            }
                            div { class: "admin-list-item-actions",
                                div { class: "admin-skeleton", style: "width:60px;height:24px;" }
                            }
                        }
                    }
                }
            } else {
                { tour_rows }
            }
        }

        if modal_open {
            Modal {
                open: true,
                title: if editing_id.read().is_some() && !editing_id.read().as_ref().unwrap().is_empty() {
                    "Редактировать тур".to_string()
                } else {
                    "Новый тур".to_string()
                },
                show_close: true,
                on_close: move |_| { clear_form.call(()); editing_id.set(None); },
                div { class: "admin-form",
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Slug URL *" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "tour-slug-name",
                            value: "{slug}",
                            oninput: move |evt| slug.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Название *" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "Название тура",
                            value: "{title}",
                            oninput: move |evt| title.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Название (EN)" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "Tour name in English",
                            value: "{title_en}",
                            oninput: move |evt| title_en.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Название (HE)" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "שם הסיור בעברית",
                            value: "{title_he}",
                            oninput: move |evt| title_he.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Описание *" }
                        textarea {
                            class: "admin-textarea",
                            placeholder: "Описание тура",
                            value: "{description}",
                            oninput: move |evt| description.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Описание (EN)" }
                        textarea {
                            class: "admin-textarea",
                            placeholder: "Tour description in English",
                            value: "{description_en}",
                            oninput: move |evt| description_en.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Описание (HE)" }
                        textarea {
                            class: "admin-textarea",
                            placeholder: "תיאור הסיור בעברית",
                            value: "{description_he}",
                            oninput: move |evt| description_he.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-row-2col",
                        div { class: "admin-form-group",
                            label { class: "admin-label", "Продолжительность (мин)" }
                            input {
                                class: "admin-input",
                                r#type: "number",
                                placeholder: "60",
                                value: "{duration}",
                                oninput: move |evt| duration.set(evt.value()),
                            }
                        }
                        div { class: "admin-form-group",
                            label { class: "admin-label", "Цена (฿)" }
                            input {
                                class: "admin-input",
                                r#type: "number",
                                placeholder: "1500",
                                value: "{price}",
                                oninput: move |evt| price.set(evt.value()),
                            }
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "URL главной картинки" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "https://example.com/tour-image.jpg",
                            value: "{image_url}",
                            oninput: move |evt| image_url.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Фотографии (URL, по одной в строке)" }
                        textarea {
                            class: "admin-textarea",
                            placeholder: "https://example.com/photo1.jpg\nhttps://example.com/photo2.jpg",
                            value: photos.read().join("\n"),
                            oninput: move |evt| {
                                let urls = evt.value()
                                    .lines()
                                    .map(|line| line.trim().to_string())
                                    .filter(|line| !line.is_empty())
                                    .collect();
                                photos.set(urls);
                            },
                        }
                    }
                    div { class: "admin-form-group",
                        div {
                            class: "admin-checkbox",
                            input {
                                r#type: "checkbox",
                                checked: "{*is_active.read()}",
                                onchange: move |evt| is_active.set(evt.value()),
                            }
                            span { "Активен" }
                        }
                    }
                    div { style: "display:flex;gap:8px;justify-content:flex-end;margin-top:var(--space-lg);",
                        button { 
                            class: "admin-btn secondary admin-btn-sm", 
                            onclick: move |_| { clear_form.call(()); editing_id.set(None); }, 
                            "Отмена" 
                        }
                        button {
                            class: "admin-btn primary admin-btn-sm",
                            disabled: *submitting.read(),
                            onclick: create_or_update,
                            if *submitting.read() { "⏳ Сохранение…" } else { "💾 Сохранить" }
                        }
                    }
                }
            }
        }

        if delete_target_id.read().is_some() {
            Modal {
                open: true,
                title: Some("Удалить тур?".to_string()),
                show_close: true,
                on_close: move |_| delete_target_id.set(None),
                div { style: "display:flex;flex-direction:column;gap:12px;",
                    p { style: "color:var(--text2);font-size:14px;", "Это навсегда удалит тур. Продолжить?" }
                    div { style: "display:flex;gap:8px;justify-content:flex-end;",
                        button { style: cancel_btn_style(), onclick: move |_| delete_target_id.set(None), "Отмена" }
                        button { style: danger_btn_style(), onclick: confirm_delete, "Удалить" }
                    }
                }
            }
        }
    }
}