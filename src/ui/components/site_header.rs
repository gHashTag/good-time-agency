//! Sticky top header in the style of the givelphuket landing: blurred bar,
//! wordmark left, section nav center (hidden on narrow screens), theme
//! toggle right.
//!
//! Gestures: a single logo tap navigates home; 5 rapid taps (800 ms window)
//! open /admin — the same secret admin entry as the home hero logo.
//!
//! `SiteHeaderLayout` is the Router layout (see `#[layout]` on `Route`):
//! it renders the header only on public screens, then `Outlet` renders the
//! matched route. Inside the router tree `use_route` works, so visibility
//! updates on every navigation.

use crate::trios::i18n::t;
use crate::ui::lang::current_lang;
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
    let lang = current_lang();
    let quests_label = t(lang, crate::trios::i18n::T_NAV_QUESTS).to_string();
    let calendar_label = t(lang, crate::trios::i18n::T_NAV_CALENDAR).to_string();
    let secret_label = t(lang, crate::trios::i18n::T_NAV_SECRET).to_string();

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
                    "GOOD TIME\u{00A0}",
                    span { class: "sh-logo-accent", "AGENCY" }
                }
                nav { class: "sh-nav",
                    Link { to: Route::Quests {}, "{quests_label}" }
                    Link { to: Route::Calendar {}, "{calendar_label}" }
                    Link { to: Route::SecretEvents {}, "{secret_label}" }
                }
                div { class: "sh-spacer", ThemeMark {} }
            }
        }
    }
}
