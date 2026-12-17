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

#[cfg(test)]
mod no_hardcoded_neon_text {
    use std::path::Path;

    /// Screens a user can actually reach (legacy shop routes alias to the
    /// agency home, so their neon is dead code nobody sees). Text coloured
    /// with the raw neon `#39ff14` is unreadable on the light theme — the
    /// token `--green-text` exists precisely for that (#14/#13). This guard
    /// fails when new text-neon sneaks into a reachable screen.
    #[test]
    fn reachable_screens_use_the_theme_token_for_green_text() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR"));
        let reachable = [
            "src/ui/screens/events_screen.rs",
            "src/ui/screens/orders_screen.rs",
            "src/ui/screens/admin_screen.rs",
            "src/ui/screens/quests_screen.rs",
            "src/ui/screens/calendar_screen.rs",
            "src/ui/screens/secret_events_screen.rs",
            "src/ui/screens/tours_screen.rs",
            "src/ui/screens/home_agency_screen.rs",
            "src/ui/game/garden.rs",
            "src/ui/game/shop_game.rs",
        ];
        let mut offenders = Vec::new();
        for rel in reachable {
            let Ok(src) = std::fs::read_to_string(root.join(rel)) else {
                continue;
            };
            for (i, line) in src.lines().enumerate() {
                let trimmed = line.trim_start();
                if trimmed.starts_with("//") || trimmed.starts_with("///") {
                    continue;
                }
                if (line.contains("color: #39ff14") || line.contains("color:#39ff14"))
                    && !line.contains("--green-text")
                {
                    offenders.push(format!("{}:{}: {}", rel, i + 1, trimmed));
                }
            }
        }
        assert!(
            offenders.is_empty(),
            "hardcoded neon TEXT in reachable screens (use var(--green-text)):\n  {}",
            offenders.join("\n  ")
        );
    }
}

#[cfg(test)]
mod no_foreign_bot_links {
    use std::path::Path;

    /// Every user-facing deep link must point at THIS agency's bot. Two
    /// screens already shipped a foreign bot: /profile built its referral QR
    /// on `givel_phuket_bot` (tick 66), and /referrals showed a
    /// `Woody_WeedPecker_bot` fallback outside Telegram (tick 79). The second
    /// one slipped through because the guard only looked at lines carrying a
    /// link marker — and the fallback's bot name sat on its own line.
    ///
    /// Rule: scan only the PRODUCTION part of each file (before its
    /// `#[cfg(test)]`), and flag any non-comment line naming a foreign bot.
    /// Test expectations legitimately mention those names.
    #[test]
    fn no_user_facing_link_points_at_a_foreign_bot() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR"));
        let files = [
            "src/ui/screens/profile_screen.rs",
            "src/ui/screens/services_screen.rs",
            "src/ui/screens/home_agency_screen.rs",
            "src/ui/screens/events_screen.rs",
            "src/ui/screens/tours_screen.rs",
            "src/ui/pages/referrals.rs",
            "config/partners.json",
        ];
        let mut offenders = Vec::new();
        for rel in files {
            let Ok(src) = std::fs::read_to_string(root.join(rel)) else {
                continue;
            };
            let prod = src.split("#[cfg(test)]").next().unwrap_or(&src);
            for (i, line) in prod.lines().enumerate() {
                let trimmed = line.trim_start();
                if trimmed.starts_with("//") || trimmed.starts_with("///") || trimmed.starts_with("//!") {
                    continue;
                }
                for bad in ["givel_phuket_bot", "givelphuket.com", "Woody_WeedPecker_bot"] {
                    if line.contains(bad) {
                        offenders.push(format!("{}:{}: {}", rel, i + 1, trimmed));
                    }
                }
            }
        }
        assert!(
            offenders.is_empty(),
            "a foreign bot appears in production UI code:\n  {}",
            offenders.join("\n  ")
        );
    }
}

#[cfg(test)]
mod theme_coverage_tests {
    use std::path::{Path, PathBuf};

    /// Screens whose routes alias to the agency home (see routes.rs): their
    /// palette is dead code nobody sees, so the theme guards skip them.
    /// `alias_list_matches_routes` keeps this list honest.
    const ALIASED_TO_HOME: &[&str] = &[
        "src/ui/screens/catalog_screen.rs",
        "src/ui/screens/transport_screen.rs",
        "src/ui/screens/application_screen.rs",
        "src/ui/screens/menu_screen.rs",
        "src/ui/screens/sets_screen.rs",
        "src/ui/screens/sommelier_screen.rs",
        "src/ui/screens/accessories_screen.rs",
        "src/ui/screens/tea_screen.rs",
        "src/ui/screens/cart_screen.rs",
        "src/ui/screens/checkout_screen.rs",
        // The legacy shop home itself: Route::Home mounts AgencyHomeScreen.
        "src/ui/screens/home_screen.rs",
    ];

    fn walk_rs(root: &Path, out: &mut Vec<PathBuf>) {
        let Ok(entries) = std::fs::read_dir(root) else {
            return;
        };
        for e in entries.flatten() {
            let p = e.path();
            if p.is_dir() {
                walk_rs(&p, out);
            } else if p.extension().and_then(|x| x.to_str()) == Some("rs") {
                out.push(p);
            }
        }
    }

    /// Discover every UI source file EXCEPT the aliased-away ones. Walking
    /// the tree instead of listing screens by hand: the hand list is what
    /// let /referrals live two ticks on a foreign palette — the file existed,
    /// the guard's list didn't.
    fn reachable_ui_files() -> Vec<PathBuf> {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("src/ui");
        let mut files = Vec::new();
        walk_rs(&root, &mut files);
        files.retain(|p| {
            let rel = p.strip_prefix(Path::new(env!("CARGO_MANIFEST_DIR"))).unwrap_or(p);
            let rel = rel.to_string_lossy().replace('\\', "/");
            !ALIASED_TO_HOME.contains(&rel.as_str())
        });
        files.sort();
        files
    }

    /// The alias list must mirror routes.rs: every mount function that renders
    /// AgencyHomeScreen must be on it, and every entry must be a real file.
    /// Otherwise the guard's notion of "reachable" silently drifts.
    #[test]
    fn alias_list_matches_routes() {
        let routes = std::fs::read_to_string(
            Path::new(env!("CARGO_MANIFEST_DIR")).join("src/ui/routes.rs"),
        )
        .expect("read routes.rs");
        let mut aliased_mounts = Vec::new();
        let chunks: Vec<&str> = routes.split("#[component]").collect();
        for c in &chunks {
            if c.contains("AgencyHomeScreen {}") {
                if let Some(name) = c.split("fn ").nth(1) {
                    let mount = name.split('(').next().unwrap_or("").trim();
                    if !mount.is_empty() {
                        aliased_mounts.push(mount.to_string());
                    }
                }
            }
        }
        assert!(
            aliased_mounts.len() >= 8,
            "expected the legacy shop aliases (found {aliased_mounts:?})"
        );
        for mount in &aliased_mounts {
            // The screen file behind an aliased route must be on the skip list.
            let mut matched = false;
            for rel in ALIASED_TO_HOME {
                let screen = rel.trim_end_matches(".rs").rsplit('/').next().unwrap_or("");
                let snake = screen.replace("_screen", "");
                if mount.to_lowercase().starts_with(&snake.to_lowercase()[..snake.len().min(4)]) {
                    matched = true;
                }
            }
            assert!(
                matched || mount == "Home",
                "route {mount} aliases to home but is not on the skip list"
            );
        }
        for rel in ALIASED_TO_HOME {
            assert!(
                Path::new(env!("CARGO_MANIFEST_DIR")).join(rel).exists(),
                "skip list references a missing file: {rel}"
            );
        }
    }

    /// Text in raw neon `#39ff14` is unreadable on the light theme. Any
    /// reachable screen must use the `--green-text` token (issue #14/#13).
    #[test]
    fn no_hardcoded_neon_text_in_reachable_screens() {
        let mut offenders = Vec::new();
        for path in reachable_ui_files() {
            let rel = path
                .strip_prefix(Path::new(env!("CARGO_MANIFEST_DIR")))
                .unwrap_or(&path)
                .to_string_lossy()
                .replace('\\', "/");
            let Ok(src) = std::fs::read_to_string(&path) else {
                continue;
            };
            let prod = src.split("#[cfg(test)]").next().unwrap_or(&src);
            for (i, line) in prod.lines().enumerate() {
                let trimmed = line.trim_start();
                if trimmed.starts_with("//") || trimmed.starts_with("///") || trimmed.starts_with("//!") {
                    continue;
                }
                if (line.contains("color: #39ff14") || line.contains("color:#39ff14"))
                    && !line.contains("--green-text")
                {
                    offenders.push(format!("{}:{}", rel, i + 1));
                }
            }
        }
        assert!(
            offenders.is_empty(),
            "hardcoded neon TEXT in reachable screens:\\n  {}",
            offenders.join("\\n  ")
        );
    }

    /// The legacy dark-blue surfaces (#16213e / #0f0f1a / #2a2a4a) render as
    /// dark cards in the light theme — the "по цвету не подходит" class.
    /// A full repaint is its own piece of work (the admin panel alone has
    /// 34), so this is a RATCHET: the count in reachable screens may fall,
    /// never rise. Baseline 96, measured 2026-12-17 (tick 81) with the alias
    /// list corrected — the first manual count (73) excluded home_screen,
    /// tech_tree, success and order_detail by mistake, and two of those are
    /// reachable. Measure with the guard itself, not by hand.
    /// Baselines, each lowered by a measured cleanup: 96 (t81 discovery) → 93
    /// (t82 status_stepper/set_card + quest QR, the last also a bug fix —
    /// neon-on-dark QR made phone cameras fail) → 88 (t83 ops panel) → 81
    /// (t84 events screen) → 31 (t88 orders+tech_tree+garden) (t87 shop_game+garden_screen) (t86 success+order_detail, 58 literals) (t85 admin panel: 27 borders + 5 dashed/top + 2 loading chips). Lower it when you clean up; a ratchet that can
    /// only fall is a debt meter, not a cage.
    ///
    /// Deliberate exceptions, NOT debt: the hidden #error-box diagnostic in
    /// index.html stays a dark alert by design (invisible unless the app is
    /// already failing), and the ok/warn/bad status chips keep their semantic
    /// colours — both excluded on purpose, or the port would lie.
    #[test]
    fn legacy_surface_count_never_rises() {
        let bad = ["#16213e", "#0f0f1a", "#2a2a4a"];
        let mut per_file = Vec::new();
        let mut total = 0usize;
        for path in reachable_ui_files() {
            let rel = path
                .strip_prefix(Path::new(env!("CARGO_MANIFEST_DIR")))
                .unwrap_or(&path)
                .to_string_lossy()
                .replace('\\', "/");
            let Ok(src) = std::fs::read_to_string(&path) else {
                continue;
            };
            let prod = src.split("#[cfg(test)]").next().unwrap_or(&src);
            let n = prod.lines().filter(|l| bad.iter().any(|b| l.contains(b))).count();
            if n > 0 {
                per_file.push(format!("{}: {}", rel, n));
                total += n;
            }
        }
        assert!(
            total <= 0,
            "legacy dark surfaces grew to {total} (baseline 0:\\n  {}",
            per_file.join("\\n  ")
        );
    }
}
