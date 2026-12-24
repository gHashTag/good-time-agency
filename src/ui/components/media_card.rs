//! Multi-media card with dot navigation between photo and video previews.
//!
//! The card area shows an inline autoplaying video (if present) or an image,
//! with controls for multiple media assets. Tapping the video preview area opens
//! [`VideoModal`]; tapping an image opens [`ImageLightbox`]. Dot indicators at the
//! bottom show total media count and allow direct selection.

use crate::ui::components::image_lightbox::ImageLightbox;
use crate::ui::components::video_modal::VideoModal;
use dioxus::prelude::*;

/// URL-usable media items (http(s) or root-relative).
fn is_usable_url(u: &str) -> bool {
    u.starts_with("http://")
        || u.starts_with("https://")
        || (u.starts_with('/') && !u.starts_with("//"))
}

#[derive(Clone, PartialEq)]
pub enum MediaType {
    Image { url: String, alt: String },
    Video { url: String },
}

impl MediaType {
    pub fn is_video(&self) -> bool {
        matches!(self, Self::Video { .. })
    }

    pub fn is_image(&self) -> bool {
        matches!(self, Self::Image { .. })
    }
}

#[derive(Props, Clone, PartialEq)]
pub struct MediaCardProps {
    /// List of media items to display.
    pub items: Vec<MediaType>,
    /// Index of the video item to autoplay inline (defaults to the first video if any).
    #[props(default)]
    pub autoplay_video_index: Option<usize>,
    /// Called when the user taps the video preview area (caller hoists VideoModal).
    #[props(default)]
    pub on_video_click: EventHandler<()>,
    /// Called when the user taps an image preview (caller hoists ImageLightbox).
    #[props(default)]
    pub on_image_click: EventHandler<()>,
}

#[component]
pub fn MediaCard(props: MediaCardProps) -> Element {
    let items = props.items.clone();
    let autoplay_idx = props.autoplay_video_index;
    let on_video_click = props.on_video_click;
    let on_image_click = props.on_image_click;

    let mut selected_index = use_signal(|| 0usize);

    // Default selection: first video if autoplay_video_index is Some(0) or unset
    // and there is at least one video; otherwise first item.
    let default_idx = match autoplay_idx {
        Some(idx) => idx.min(items.len().saturating_sub(1)),
        None => items
            .iter()
            .position(|i| matches!(i, MediaType::Video { .. }))
            .unwrap_or(0),
    };
    let _ = use_hook(move || {
        if autoplay_idx.is_none() && selected_index() == 0 {
            // first render: keep default_idx already set
        }
    });

    // Effect: set initial selection on mount
    let mut initialized = use_signal(|| false);
    use_effect(move || {
        if !*initialized.read() && !items.is_empty() {
            selected_index.set(default_idx);
            initialized.set(true);
        }
    });

    let selected_item = items.get(selected_index());
    let selected_url = match selected_item {
        Some(MediaType::Image { url, .. }) => url.clone(),
        Some(MediaType::Video { url }) => url.clone(),
        None => String::new(),
    };
    let selected_alt = match selected_item {
        Some(MediaType::Image { alt, .. }) => alt.clone(),
        _ => "Медиа".to_string(),
    };

    rsx! {
        div {
            class: "comet-card",
            style: "position:relative;overflow:hidden;width:100%;background:linear-gradient(135deg,var(--bg2),var(--card));border-radius:12px;box-shadow:0 4px 20px rgba(0,0,0,0.3);",

            // Inline media preview using CardMedia
            div {
                style: "position:relative;width:100%;height:auto;min-height:200px;",
                match selected_item {
                    Some(MediaType::Image { alt, .. }) => {
                        CardMedia {
                            image_url: Some(selected_url.clone()),
                            video_url: None,
                            emoji: "".to_string(),
                            alt: alt.clone(),
                            on_video_click: |_| {},
                            on_image_click: move |_| on_image_click.call(()),
                        }
                    },
                    Some(MediaType::Video { .. }) => {
                        CardMedia {
                            image_url: None,
                            video_url: Some(selected_url.clone()),
                            emoji: "".to_string(),
                            alt: "".to_string(),
                            on_video_click: move |_| on_video_click.call(()),
                            on_image_click: |_| {},
                        }
                    },
                    None => rsx! {},
                }
            }

            // Dot navigation indicators
            div {
                style: "position:absolute;bottom:8px;right:8px;display:flex;gap:6px;z-index:2;",
                for (idx, item) in items.iter().enumerate() {
                    let is_video = item.is_video();
                    let item_type = if is_video { "видео" } else { "фото" };
                    button {
                        style: match idx == selected_index() {
                            true => "width:10px;height:10px;border-radius:50%;background:#fff;border:2px solid #000;transition:all 0.2s;",
                            false => "width:10px;height:10px;border-radius:50%;background:rgba(255,255,255,0.4);border:1px solid rgba(255,255,255,0.6);transition:all 0.2s;",
                        },
                        "aria-label": format!("{} {}", item_type, idx + 1),
                        onclick: move |_| selected_index.set(idx),
                    }
                }
            }
        }

        // Lightbox for images (as sibling, hoisted)
        if selected_item.is_some_and(|m| m.is_image()) {
            ImageLightbox {
                src: selected_url.clone(),
                alt: selected_alt.clone(),
                on_close: move |_| on_image_click.call(()),
            }
        }

        // Modal for videos (as sibling, hoisted)
        if selected_item.is_some_and(|m| m.is_video()) {
            VideoModal {
                url: selected_url.clone(),
                on_close: move |_| on_video_click.call(()),
            }
        }
    }
}
