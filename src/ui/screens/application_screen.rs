//! TURBOTBOT CONCIERGE — структурированный опросник из turbobot_concierge.t27

use crate::trios::core::Lang;
use crate::trios::i18n::{
    t,
    T_APP_A_MANAGER_WILL_CONTACT_YOU_SHORTLY,
    T_APP_BACK,
    T_APP_BACK_TO_CATALOG,
    T_APP_BASIC,
    T_APP_BUDGET_TIER,
    T_APP_BUSINESS,
    T_APP_CANCEL,
    T_APP_CONCIERGE_REQUEST,
    T_APP_CONFIRMATION,
    T_APP_CONTACT,
    T_APP_DESCRIBE_TASK,
    T_APP_DETAILS,
    T_APP_DONE,
    T_APP_FILL_REQUIRED_FIELDS,
    T_APP_FLEXIBLE,
    T_APP_HOME,
    T_APP_IMMEDIATE,
    T_APP_NEXT,
    T_APP_PERSONAL,
    T_APP_PHONE_TELEGRAM,
    T_APP_PREFERENCES,
    T_APP_PREMIUM,
    T_APP_PRICE_MULTIPLIER,
    T_APP_REQUEST_SUBMITTED,
    T_APP_REVIEW_DATA_BEFORE_SUBMIT_AFTER_CONFIRMA,
    T_APP_SERVICE_TYPE,
    T_APP_STANDARD,
    T_APP_SUBMIT,
    T_APP_SUBSERVICE,
    T_APP_TECH,
    T_APP_THIS_WEEK,
    T_APP_TODAY,
    T_APP_TOMORROW,
    T_APP_URGENCY,
    T_APP_VIP,
};
use crate::ui::components::bottom_nav::BottomNav;
use crate::ui::concierge_state::{
    generate_request_id_ctx, get_session_seq, next_step, pricing_multiplier, step_valid,
    ConciergeState, ConciergeStep, RequestContext, RequestSurface,
};
use crate::ui::lang::current_lang;
use crate::ui::routes::Route;
use crate::ui::theme::BrandBar;
use crate::ui::turbobot_catalog::{
    pricing_multiplier as catalog_pricing, service_name as catalog_service_name, subservice_name,
    tier_name, urgency_name, ServiceCategory, Tier, Urgency,
};
use dioxus::prelude::*;

#[component]
pub fn ApplicationScreen() -> Element {
    let lang = current_lang();
    let nav = navigator();
    let mut state = use_signal(ConciergeState::default);
    let mut error_msg = use_signal(|| String::new());

    // Consume a category preselected on the catalog screen: select the
    // service type and advance to the subservice step.
    use_effect(move || {
        if let Some(idx) = crate::trios::store::take_category_preselect() {
            if state.peek().service_type.is_none() {
                state.write().service_type = Some(idx);
                state.write().step = ConciergeStep::Subservice;
            }
        }
    });

    let step_index = state.read().step as u32;
    let total_steps = 8;

    let step_title = match state.read().step {
        ConciergeStep::ServiceType => {
            t(lang, T_APP_SERVICE_TYPE)
        }
        ConciergeStep::Subservice => {
            t(lang, T_APP_SUBSERVICE)
        }
        ConciergeStep::Urgency => {
            t(lang, T_APP_URGENCY)
        }
        ConciergeStep::Details => {
            t(lang, T_APP_DETAILS)
        }
        ConciergeStep::Budget => {
            t(lang, T_APP_BUDGET_TIER)
        }
        ConciergeStep::Preferences => {
            t(lang, T_APP_PREFERENCES)
        }
        ConciergeStep::Contact => {
            t(lang, T_APP_CONTACT)
        }
        ConciergeStep::Confirmation => {
            t(lang, T_APP_CONFIRMATION)
        }
        ConciergeStep::Done => {
            t(lang, T_APP_DONE)
        }
    };

    let handle_next = move |_| {
        let current = state.read().step;
        if !step_valid(&state.read(), current) {
            error_msg.set(t(lang, T_APP_FILL_REQUIRED_FIELDS).to_string());
            return;
        }
        error_msg.set(String::new());
        let next = next_step(current);
        state.write().step = next;
    };

    let handle_back = move |_| {
        let current = state.read().step;
        match current {
            ConciergeStep::ServiceType => {}
            ConciergeStep::Subservice => state.write().step = ConciergeStep::ServiceType,
            ConciergeStep::Urgency => state.write().step = ConciergeStep::Subservice,
            ConciergeStep::Details => state.write().step = ConciergeStep::Urgency,
            ConciergeStep::Budget => state.write().step = ConciergeStep::Details,
            ConciergeStep::Preferences => state.write().step = ConciergeStep::Budget,
            ConciergeStep::Contact => state.write().step = ConciergeStep::Preferences,
            ConciergeStep::Confirmation => state.write().step = ConciergeStep::Contact,
            ConciergeStep::Done => state.write().step = ConciergeStep::Confirmation,
        }
    };

    let is_done = state.read().step == ConciergeStep::Done;

    if is_done {
        let state_read = state.read();
        // Ensure request context exists
        let ctx = if let Some(c) = &state_read.request_context {
            c.clone()
        } else {
            RequestContext {
                surface: RequestSurface::Web,
                seq: get_session_seq(),
            }
        };
        let service_type = state_read.service_type.unwrap_or(0) as u32;
        let service_cat = match service_type {
            0 => ServiceCategory::Home,
            1 => ServiceCategory::Business,
            2 => ServiceCategory::Personal,
            3 => ServiceCategory::Tech,
            4 => ServiceCategory::Vip,
            _ => ServiceCategory::Home,
        };
        let service_name_human = catalog_service_name(service_cat, lang);
        let sub_name = state_read.subservice.as_deref().unwrap_or("");
        let sub_display = if !sub_name.is_empty() {
            subservice_name(sub_name, lang)
        } else {
            ""
        };
        let urgency = match state_read.urgency.unwrap_or(4) {
            0 => Urgency::Immediate,
            1 => Urgency::Today,
            2 => Urgency::Tomorrow,
            3 => Urgency::ThisWeek,
            _ => Urgency::Flexible,
        };
        let urgency_disp = urgency_name(urgency, lang);
        let tier = match state_read.budget.unwrap_or(0) {
            0 => Tier::Basic,
            1 => Tier::Standard,
            2 => Tier::Premium,
            3 => Tier::Vip,
            _ => Tier::Basic,
        };
        let tier_disp = tier_name(tier, lang);
        let mult = catalog_pricing(
            service_type,
            state_read.urgency.unwrap_or(4),
            state_read.budget.unwrap_or(0),
        );
        let request_id = generate_request_id_ctx(&ctx);
        rsx! {
            div { class: "app-container",
                BrandBar { title: t(lang, T_APP_REQUEST_SUBMITTED) }
                div { class: "plain-card",
                    style: "text-align:center;padding:24px;",
                    div { style: "font-weight:600;font-size:18px;margin-bottom:8px;", "{request_id}" }
                    div { style: "font-size:13px;color:var(--text-secondary);margin-bottom:12px;", "{service_name_human}" }
                    if !sub_display.is_empty() {
                        div { style: "font-size:13px;color:var(--text-secondary);margin-bottom:4px;", "{sub_display}" }
                    }
                    div { style: "font-size:13px;color:var(--text-secondary);margin-bottom:4px;", "{urgency_disp} • {tier_disp}" }
                    div { style: "font-size:13px;", "{t(lang, T_APP_PRICE_MULTIPLIER)}{mult}" }
                    div { style: "font-size:13px;margin-top:8px;color:var(--text-secondary);", "{t(lang, T_APP_A_MANAGER_WILL_CONTACT_YOU_SHORTLY)}" }
                }
                button {
                    class: "obj-btn",
                    onclick: move |_| { nav.push(Route::Catalog {}); },
                    { t(lang, T_APP_BACK_TO_CATALOG) }
                }
                BottomNav {}
            }
        }
    } else {
        rsx! {
            div { class: "app-container",
                BrandBar { title: t(lang, T_APP_CONCIERGE_REQUEST) }
                div { class: "form-card",
                    div { class: "form-body",
                        div { style: "font-size:12px;color:var(--text-secondary);margin-bottom:8px;", "Шаг {step_index + 1} из {total_steps}" }
                        div { style: "font-weight:600;font-size:16px;margin-bottom:16px;", "{step_title}" }
                        if !error_msg.read().is_empty() {
                            div { style: "color:#ff4757;font-size:12px;margin-bottom:8px;", "{error_msg.read()}" }
                        }
                        match state.read().step {
                            ConciergeStep::ServiceType => rsx! {
                                div { style: "display:flex;gap:8px;flex-wrap:wrap;",
                                    for i in 0..5 {
                                        button {
                                            class: if state.read().service_type == Some(i as u32) { "obj-btn" } else { "obj-btn secondary" },
                                            onclick: move |_| { state.write().service_type = Some(i as u32); },
                                            { t(lang, match i as u32 { 0 => T_APP_HOME, 1 => T_APP_BUSINESS, 2 => T_APP_PERSONAL, 3 => T_APP_TECH, 4 => T_APP_VIP, _ => "" }) }
                                        }
                                    }
                                }
                            },
                            ConciergeStep::Subservice => {
                                let service_type = state.read().service_type.unwrap_or(0);
                                let subs = match service_type {
                                    0 => crate::ui::turbobot_catalog::SUBSERVICES_HOME,
                                    1 => crate::ui::turbobot_catalog::SUBSERVICES_BUSINESS,
                                    2 => crate::ui::turbobot_catalog::SUBSERVICES_PERSONAL,
                                    3 => crate::ui::turbobot_catalog::SUBSERVICES_TECH,
                                    4 => crate::ui::turbobot_catalog::SUBSERVICES_VIP,
                                    _ => crate::ui::turbobot_catalog::SUBSERVICES_HOME,
                                };
                                rsx! {
                                    div { style: "display:flex;gap:8px;flex-wrap:wrap;",
                                        for s in subs.iter() {
                                            button {
                                                class: if state.read().subservice.as_deref() == Some(s.key) { "obj-btn" } else { "obj-btn secondary" },
                                                onclick: move |_| { state.write().subservice = Some(s.key.to_string()); },
                                                { if lang == Lang::Russian { s.name_ru } else { s.name_en } }
                                            }
                                        }
                                    }
                                }
                            }
                            ConciergeStep::Urgency => rsx! {
                                div { style: "display:flex;gap:8px;flex-wrap:wrap;",
                                    for i in 0..5 {
                                        button {
                                            class: if state.read().urgency == Some(i as u32) { "obj-btn" } else { "obj-btn secondary" },
                                            onclick: move |_| { state.write().urgency = Some(i as u32); },
                                            { t(lang, match i as u32 { 0 => T_APP_IMMEDIATE, 1 => T_APP_TODAY, 2 => T_APP_TOMORROW, 3 => T_APP_THIS_WEEK, 4 => T_APP_FLEXIBLE, _ => "" }) }
                                        }
                                    }
                                }
                            },
                            ConciergeStep::Details => rsx! {
                                textarea {
                                    class: "field",
                                    placeholder: t(lang, T_APP_DESCRIBE_TASK),
                                    value: "{state.read().details}",
                                    oninput: move |e: Event<FormData>| { state.write().details = e.value(); },
                                    style: "min-height:90px;resize:vertical;"
                                }
                            },
                            ConciergeStep::Budget => rsx! {
                                div { style: "display:flex;gap:8px;flex-wrap:wrap;",
                                    for i in 0..4 {
                                        button {
                                            class: if state.read().budget == Some(i as u32) { "obj-btn" } else { "obj-btn secondary" },
                                            onclick: move |_| { state.write().budget = Some(i as u32); },
                                            { t(lang, match i as u32 { 0 => T_APP_BASIC, 1 => T_APP_STANDARD, 2 => T_APP_PREMIUM, 3 => T_APP_VIP, _ => "" }) }
                                        }
                                    }
                                }
                            },
                            ConciergeStep::Preferences => rsx! {
                                textarea {
                                    class: "field",
                                    placeholder: t(lang, T_APP_PREFERENCES),
                                    value: "{state.read().preferences}",
                                    oninput: move |e: Event<FormData>| { state.write().preferences = e.value(); },
                                    style: "min-height:70px;resize:vertical;"
                                }
                            },
                            ConciergeStep::Contact => rsx! {
                                input {
                                    class: "field",
                                    placeholder: t(lang, T_APP_PHONE_TELEGRAM),
                                    value: "{state.read().contact}",
                                    oninput: move |e: Event<FormData>| { state.write().contact = e.value(); }
                                }
                            },
                            ConciergeStep::Confirmation => rsx! {
                                div { style: "font-size:13px;color:var(--text-secondary);",
                                    { t(lang, T_APP_REVIEW_DATA_BEFORE_SUBMIT_AFTER_CONFIRMA) }
                                }
                            },
                            _ => rsx! {}
                        }
                    }
                    div { style: "display:flex;gap:8px;margin-top:16px;",
                        button {
                            class: "obj-btn secondary",
                            onclick: handle_back,
                            if state.read().step != ConciergeStep::ServiceType {
                                { t(lang, T_APP_BACK) }
                            } else {
                                { t(lang, T_APP_CANCEL) }
                            }
                        }
                        button {
                            class: "obj-btn",
                            onclick: handle_next,
                            if state.read().step == ConciergeStep::Confirmation {
                                { t(lang, T_APP_SUBMIT) }
                            } else {
                                { t(lang, T_APP_NEXT) }
                            }
                        }
                    }
                }
                BottomNav {}
            }
        }
    }
}
