with open('src/ui/screens/admin_screen.rs', 'r') as f:
    content = f.read()

# ── Create flow variables ──
old = "                               let ne = name_en(); let de = description_en(); let ee = effect_en();\n                               let fpe = flavor_profile_en(); let ste = strain_type_en();\n                               submitting.set(true);\n                               // ── Optimistic: insert immediately ──"
new = "                               let ne = name_en(); let de = description_en(); let ee = effect_en();\n                               let fpe = flavor_profile_en(); let ste = strain_type_en();\n                               let nhe = name_he(); let dhe = description_he(); let ehe = effect_he();\n                               let fphe = flavor_profile_he(); let stehe = strain_type_he();\n                               submitting.set(true);\n                               // ── Optimistic: insert immediately ──"
cnt = content.count(old)
print(f'create vars count={cnt}')
assert cnt == 1, f'create vars not found (count={cnt})'
content = content.replace(old, new, 1)

# ── Create flow AdminStrain optimistic insert ──
old = "                                   strain_type_en: if ste.is_empty() { None } else { Some(ste.clone()) },\n                                   // TZ #2 marketing flags default-off for new strains; admin"
new = "                                   strain_type_en: if ste.is_empty() { None } else { Some(ste.clone()) },\n                                   name_he: if nhe.is_empty() { None } else { Some(nhe.clone()) },\n                                   description_he: if dhe.is_empty() { None } else { Some(dhe.clone()) },\n                                   effect_he: if ehe.is_empty() { None } else { Some(ehe.clone()) },\n                                   flavor_profile_he: if fphe.is_empty() { None } else { Some(fphe.clone()) },\n                                   strain_type_he: if stehe.is_empty() { None } else { Some(stehe.clone()) },\n                                   // TZ #2 marketing flags default-off for new strains; admin"
cnt = content.count(old)
print(f'create insert count={cnt}')
assert cnt == 1, f'create insert not found (count={cnt})'
content = content.replace(old, new, 1)

# ── Create flow signal resets ──
old = "                               strain_type_en.set(String::new());\n                               auto_scroll_to_list();\n                               spawn(async move {"
new = "                               strain_type_en.set(String::new());\n                               name_he.set(String::new()); description_he.set(String::new());\n                               effect_he.set(String::new()); flavor_profile_he.set(String::new());\n                               strain_type_he.set(String::new());\n                               auto_scroll_to_list();\n                               spawn(async move {"
cnt = content.count(old)
print(f'create reset count={cnt}')
assert cnt == 1, f'create reset not found (count={cnt})'
content = content.replace(old, new, 1)

# ── Create flow API body ──
old = "                                       \"strain_type_en\": if ste.is_empty() { serde_json::Value::Null } else { ste.into() },\n                                   });\n                                   let url = format!(\"{}/api/strains\", api_base_url());"
new = "                                       \"strain_type_en\": if ste.is_empty() { serde_json::Value::Null } else { ste.into() },\n                                       \"name_he\": if nhe.is_empty() { serde_json::Value::Null } else { nhe.into() },\n                                       \"description_he\": if dhe.is_empty() { serde_json::Value::Null } else { dhe.into() },\n                                       \"effect_he\": if ehe.is_empty() { serde_json::Value::Null } else { ehe.into() },\n                                       \"flavor_profile_he\": if fphe.is_empty() { serde_json::Value::Null } else { fphe.into() },\n                                       \"strain_type_he\": if stehe.is_empty() { serde_json::Value::Null } else { stehe.into() },\n                                   });\n                                   let url = format!(\"{}/api/strains\", api_base_url());"
cnt = content.count(old)
print(f'create api body count={cnt}')
assert cnt == 1, f'create api body not found (count={cnt})'
content = content.replace(old, new, 1)

with open('src/ui/screens/admin_screen.rs', 'w') as f:
    f.write(content)

print('Create flow Hebrew edits applied successfully')
