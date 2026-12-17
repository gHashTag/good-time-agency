//! Sticky top header in the style of the givelphuket landing: blurred bar,
//! wordmark left, language + theme toggles right. Owner order: the header
//! carries NO navigation menu — only the language and theme controls.
//!
//! Gestures: a single logo tap navigates home; 5 rapid taps (800 ms window)
//! open /admin — the same secret admin entry as the home hero logo.
//!
//! `SiteHeaderLayout` is the Router layout (see `#[layout]` on `Route`):
//! it renders the header only on public screens, then `Outlet` renders the
//! matched route. Inside the router tree `use_route` works, so visibility
//! updates on every navigation.

use crate::trios::core::Lang;
use crate::ui::routes::Route;
use crate::ui::theme::ThemeMark;
use dioxus::prelude::*;

/// Router layout: header + outlet. Lives inside the Router, so route hooks
/// are legal here.
#[component]
pub fn SiteHeaderLayout() -> Element {
    let route = use_route();
    let public = matches!(
        route,
        Route::Home {}
            | Route::Quests {}
            | Route::Calendar {}
            | Route::Events {}
            | Route::SecretEvents {}
            | Route::MyBookings {}
            | Route::AboutAgency {}
            | Route::Services {}
            | Route::Tours {}
            | Route::Referrals {}
    );
    rsx! {
        if public {
            SiteHeader {}
        }
        Outlet::<Route> {}
    }
}

#[component]
pub fn SiteHeader() -> Element {
    let lang = crate::ui::lang::current_lang();
    // Пилюля показывает язык, на который переключит СЛЕДУЮЩИЙ тап:
    // RU -> EN -> HE (עב) -> RU. Третий язык — иврит (израильская община
    // на Пангане, приказ владельца 2026-12-10).
    let (next, label) = match lang {
        Lang::Russian => (Lang::English, "EN"),
        Lang::English => (Lang::Hebrew, "עב"),
        _ => (Lang::Russian, "RU"),
    };

    let mut logo_taps = use_signal(|| 0u32);
    let mut last_tap = use_signal(|| 0u64);
    let nav_for_logo = navigator();
    let logo_onclick = move |_| {
        let now = js_sys::Date::now() as u64;
        let dt = now.saturating_sub(last_tap());
        // Reset counter if taps pause for more than 800 ms.
        let count = if dt > 800 { 1 } else { logo_taps() + 1 };
        logo_taps.set(count);
        last_tap.set(now);
        if count >= 5 {
            // Secret admin entry.
            logo_taps.set(0);
            nav_for_logo.push(Route::Admin {});
        } else if count == 1 {
            // Ordinary single tap: the wordmark leads home, like givel's.
            nav_for_logo.push(Route::Home {});
        }
    };

    rsx! {
        header { class: "site-header",
            div { class: "sh-wrap",
                button {
                    class: "sh-logo",
                    aria_label: "Good Time Agency",
                    onclick: logo_onclick,
                    img {
                        src: "{crate::ui::assets::logo::MAIN}",
                        class: "sh-logo-img",
                        alt: "",
                        draggable: false,
                    },
                    "GOOD TIME\u{00A0}",
                    span { class: "sh-logo-accent", "AGENCY" }
                }
                div { class: "sh-spacer",
                    button {
                        class: "sh-lang",
                        aria_label: "switch language",
                        title: "language",
                        onclick: move |_| crate::ui::lang::set_app_lang(next),
                        "{label}"
                    }
                    ThemeMark {}
                }
            }
        }
    }
}
