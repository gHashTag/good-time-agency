//! Compile-time-ish guards for the config files that ship INTO the wasm.
//!
//! `config/partners.json` is `include_str!`-ed by the services screen, so a
//! typo in it is a broken screen with no server-side error to notice. The
//! same reasoning as `tours_catalog_tests`: a data defect nobody clicks is
//! invisible until a guest finds it.

#[cfg(test)]
mod partners_config_tests {
    use std::path::Path;

    fn cfg() -> serde_json::Value {
        let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("config/partners.json");
        let raw = std::fs::read_to_string(path).expect("read config/partners.json");
        serde_json::from_str(&raw).expect("config/partners.json is valid JSON")
    }

    /// Every service entry must be renderable: a title in all three
    /// languages, an icon, and a link. A missing link renders a dead card.
    #[test]
    fn every_service_is_renderable() {
        let cfg = cfg();
        let services = cfg["services"].as_array().expect("services array");
        assert!(!services.is_empty(), "the services list must not be empty");
        let mut links = Vec::new();
        for (i, s) in services.iter().enumerate() {
            for field in ["title_ru", "title_en", "title_he", "link", "ico"] {
                let v = s.get(field).and_then(|x| x.as_str()).unwrap_or("");
                assert!(
                    !v.trim().is_empty(),
                    "service #{} ({}) has an empty {} — the card renders broken",
                    i,
                    s.get("id").and_then(|x| x.as_str()).unwrap_or("?"),
                    field
                );
            }
            let link = s["link"].as_str().unwrap();
            assert!(
                link.starts_with("http://") || link.starts_with("https://") || link.starts_with('/'),
                "service #{} link must be a URL or a route: {link}",
                i
            );
            links.push(link.to_string());
        }
        let mut uniq = links.clone();
        uniq.sort();
        uniq.dedup();
        assert_eq!(uniq.len(), links.len(), "duplicate service links: {links:?}");
    }

    /// Exactly one partner card, fully spelled out — it is the monetised
    /// card on both the home screen and the services screen.
    #[test]
    fn the_partner_card_is_complete() {
        let cfg = cfg();
        let p = &cfg["partner"];
        for field in ["name", "url", "cta_ru", "cta_en", "cta_he"] {
            let v = p.get(field).and_then(|x| x.as_str()).unwrap_or("");
            assert!(!v.trim().is_empty(), "partner.{} is empty", field);
        }
        assert!(
            p["url"].as_str().unwrap().starts_with("http"),
            "partner.url must be http(s)"
        );
    }

    /// No service may point at the old project's bot — that door cost a
    /// tick of its own (tick 66) and `no_foreign_bot_links` now guards the
    /// source; this pins the config side too.
    #[test]
    fn no_service_points_at_the_old_project() {
        let cfg = cfg();
        let blob = cfg.to_string();
        for bad in ["givel_phuket_bot", "givelphuket.com"] {
            assert!(!blob.contains(bad), "config still links to {bad}");
        }
    }
}
