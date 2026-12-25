with open('src/ui/screens/admin_screen.rs', 'r') as f:
    content = f.read()

# ── EditStrainCard: Hebrew signals after strain_type_en ──
old = "    let mut strain_type_en = use_signal(|| item.strain_type_en.clone().unwrap_or_default());\n    // TZ #2 marketing signals — pre-seeded from the row, dispatched via the"
new = "    let mut strain_type_en = use_signal(|| item.strain_type_en.clone().unwrap_or_default());\n    let mut name_he = use_signal(|| item.name_he.clone().unwrap_or_default());\n    let mut description_he = use_signal(|| item.description_he.clone().unwrap_or_default());\n    let mut effect_he = use_signal(|| item.effect_he.clone().unwrap_or_default());\n    let mut flavor_profile_he = use_signal(|| item.flavor_profile_he.clone().unwrap_or_default());\n    let mut strain_type_he = use_signal(|| item.strain_type_he.clone().unwrap_or_default());\n    // TZ #2 marketing signals — pre-seeded from the row"
cnt = content.count(old)
print(f'edit signals count={cnt}')
assert cnt == 1, f'edit signals not found (count={cnt})'
content = content.replace(old, new, 1)

# ── EditStrainCard: Hebrew extraction vars ──
old = "                           let ne = name_en(); let de = description_en(); let ee = effect_en();\n                           let fpe = flavor_profile_en(); let ste = strain_type_en();\n                           // Marketing values (TZ #2)"
new = "                            let ne = name_en(); let de = description_en(); let ee = effect_en();\n                            let fpe = flavor_profile_en(); let ste = strain_type_en();\n                            let nhe = name_he(); let dhe = description_he(); let ehe = effect_he();\n                            let fphe = flavor_profile_he(); let stehe = strain_type_he();\n                            // Marketing values (TZ #2)"
cnt = content.count(old)
print(f'edit vars count={cnt}')
assert cnt == 1, f'edit vars not found (count={cnt})'
content = content.replace(old, new, 1)

# ── EditStrainCard: Hebrew fields in cache optimistic update ──
old = "                               s.strain_type_en = if ste.is_empty() { None } else { Some(ste.clone()) };\n                               s.is_strain_of_day = sotd_b;"
new = "                               s.strain_type_en = if ste.is_empty() { None } else { Some(ste.clone()) };\n                               s.name_he = if nhe.is_empty() { None } else { Some(nhe.clone()) };\n                               s.description_he = if dhe.is_empty() { None } else { Some(dhe.clone()) };\n                               s.effect_he = if ehe.is_empty() { None } else { Some(ehe.clone()) };\n                               s.flavor_profile_he = if fphe.is_empty() { None } else { Some(fphe.clone()) };\n                               s.strain_type_he = if stehe.is_empty() { None } else { Some(stehe.clone()) };\n                               s.is_strain_of_day = sotd_b;"
cnt = content.count(old)
print(f'edit cache count={cnt}')
assert cnt == 1, f'edit cache not found (count={cnt})'
content = content.replace(old, new, 1)

# ── EditStrainCard: Hebrew fields in API body ──
old = "                                   \"strain_type_en\": if ste.is_empty() { serde_json::Value::Null } else { ste.into() },\n                                   // TZ #2 marketing fields. Send them all every save so the"
new = "                                   \"strain_type_en\": if ste.is_empty() { serde_json::Value::Null } else { ste.into() },\n                                   \"name_he\": if nhe.is_empty() { serde_json::Value::Null } else { nhe.into() },\n                                   \"description_he\": if dhe.is_empty() { serde_json::Value::Null } else { dhe.into() },\n                                   \"effect_he\": if ehe.is_empty() { serde_json::Value::Null } else { ehe.into() },\n                                   \"flavor_profile_he\": if fphe.is_empty() { serde_json::Value::Null } else { fphe.into() },\n                                   \"strain_type_he\": if stehe.is_empty() { serde_json::Value::Null } else { stehe.into() },\n                                   // TZ #2 marketing fields. Send them all every save so the"
cnt = content.count(old)
print(f'edit api body count={cnt}')
assert cnt == 1, f'edit api body not found (count={cnt})'
content = content.replace(old, new, 1)

with open('src/ui/screens/admin_screen.rs', 'w') as f:
    f.write(content)

print('EditStrainCard Hebrew edits applied successfully')
