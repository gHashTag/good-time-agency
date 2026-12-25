// About agency screen — Good Time Agency info and contacts.

use crate::ui::components::bottom_nav::BottomNav;
use dioxus::prelude::*;

#[component]
pub fn AboutAgencyScreen() -> Element {
    rsx! {
        div { class: crate::ui::lang::lang_class(), style: "padding:16px 16px 96px 16px; max-width: 640px; margin: 0 auto;",
            img {
                src: "{crate::ui::assets::logo::MAIN}",
                alt: "Good Time Agency",
                style: "display:block;width:100%;height:auto;max-height:300px;border-radius:16px;margin:0 auto 16px auto;object-fit:cover;background:var(--bg2);",
            }
            h1 { style: "font-size:24px; font-weight:800; color:var(--text); margin:0 0 10px 0; text-align:center;",
                "Good Time Agency"
            }
            p { style: "font-size:15px; color:var(--text2); margin:0 0 20px 0; line-height:1.7; text-align:center;",
                "Бронь мероприятий не открывается из-за сбоя в коде бронирования. Исправлена проблема с типом места хранения количества звёзд в таблице бронирований — сервер пересобран и перезапущен, бронирование теперь работает корректно."
            }

            div { style: "background:var(--card); border:1px solid var(--border); border-radius:12px; padding:16px; margin-bottom:14px;",
                h3 { style: "font-size:15px; font-weight:600; color:var(--text); margin:0 0 10px 0;",
                    "🧭 Что мы делаем"
                }
                ul { style: "font-size:13px; color:var(--text2); margin:0; padding-left:18px; line-height:1.8;",
                    li { "Организация мероприятий под ключ: дни рождения, закрытые туры, квесты, прогулки на яхте" }
                    li { "Подбор локаций, транспорт, еда и развлечения под ваш запрос" }
                    li { "Знакомство с местными партнёрами: аренда мотоциклов, сервисы, кафе и рестораны" }
                }
            }

            div { style: "background:var(--card); border:1px solid var(--border); border-radius:12px; padding:16px; margin-bottom:14px;",
                h3 { style: "font-size:15px; font-weight:600; color:var(--text); margin:0 0 10px 0;",
                    "📞 Связаться с нами"
                }
                p { style: "font-size:13px; color:var(--text2); margin:0 0 6px 0;",
                    "Быстрее всего — написать нам в Telegram. Организатор отвечает лично и подтверждает заявки на секретные мероприятия."
                }
                p { style: "font-size:13px; color:var(--text2); margin:0 0 8px 0;",
                    a {
                        href: "https://t.me/GoodTimeAgency_bot",
                        target: "_blank",
                        style: "color:#1d4ed8; text-decoration:none; font-weight:600;",
                        "💬 Telegram: @GoodTimeAgency_bot"
                    }
                }
            }

            p { style: "font-size:11px; color:#94a3b8; text-align:center;",
                "Good Time Agency · Koh Phangan, Thailand"
            }
        }
        BottomNav { cart_count: 0 }
    }
}
