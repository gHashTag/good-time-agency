with open('src/ui/screens/admin_screen.rs', 'r') as f:
    content = f.read()

# 1. Add Hebrew signals after strain_type_en signal
old = "    let mut strain_type_en = use_signal(String::new);\n    let mut status = use_signal(String::new);"
new = "    let mut strain_type_en = use_signal(String::new);\n    let mut name_he = use_signal(String::new);\n    let mut description_he = use_signal(String::new);\n    let mut effect_he = use_signal(String::new);\n    let mut flavor_profile_he = use_signal(String::new);\n    let mut strain_type_he = use_signal(String::new);\n    let mut status = use_signal(String::new);"
assert content.count(old) == 1, f'strain_type_en signal not found (count={content.count(old)})'
content = content.replace(old, new, 1)

# 2. Add Hebrew extraction variables in strain create
old = "                                let ne = name_en(); let de = description_en(); let ee = effect_en();\n                                let fpe = flavor_profile_en(); let ste = strain_type_en();\n                                submitting.set(true);"
new = "                                let ne = name_en(); let de = description_en(); let ee = effect_en();\n                                let fpe = flavor_profile_en(); let ste = strain_type_en();\n                                let nhe = name_he(); let dhe = description_he(); let ehe = effect_he();\n                                let fphe = flavor_profile_he(); let stehe = strain_type_he();\n                                submitting.set(true);"
assert content.count(old) == 1, f'strain create vars not found (count={content.count(old)})'
content = content.replace(old, new, 1)

# 3. Add Hebrew fields to AdminStrain optimistic insert
old = "                                    strain_type_en: if ste.is_empty() { None } else { Some(ste.clone()) },\n                                    // TZ #2 marketing flags default-off"
new = "                                    strain_type_en: if ste.is_empty() { None } else { Some(ste.clone()) },\n                                    name_he: if nhe.is_empty() { None } else { Some(nhe.clone()) },\n                                    description_he: if dhe.is_empty() { None } else { Some(dhe.clone()) },\n                                    effect_he: if ehe.is_empty() { None } else { Some(ehe.clone()) },\n                                    flavor_profile_he: if fphe.is_empty() { None } else { Some(fphe.clone()) },\n                                    strain_type_he: if stehe.is_empty() { None } else { Some(stehe.clone()) },\n                                    // TZ #2 marketing flags default-off"
assert content.count(old) == 1, f'strain insert not found (count={content.count(old)})'
content = content.replace(old, new, 1)

# 4. Reset Hebrew signals after strain create
old = "                                strain_type_en.set(String::new());\n                                auto_scroll_to_list();"
new = "                                strain_type_en.set(String::new());\n                                name_he.set(String::new()); description_he.set(String::new());\n                                effect_he.set(String::new()); flavor_profile_he.set(String::new());\n                                strain_type_he.set(String::new());\n                                auto_scroll_to_list();"
assert content.count(old) == 1, f'strain reset not found (count={content.count(old)})'
content = content.replace(old, new, 1)

# 5. Add Hebrew fields to strain API body
old = '                                        "strain_type_en": if ste.is_empty() { serde_json::Value::Null } else { ste.into() },\n                                    });'
new = '                                        "strain_type_en": if ste.is_empty() { serde_json::Value::Null } else { ste.into() },\n                                        "name_he": if nhe.is_empty() { serde_json::Value::Null } else { nhe.into() },\n                                        "description_he": if dhe.is_empty() { serde_json::Value::Null } else { dhe.into() },\n                                        "effect_he": if ehe.is_empty() { serde_json::Value::Null } else { ehe.into() },\n                                        "flavor_profile_he": if fphe.is_empty() { serde_json::Value::Null } else { fphe.into() },\n                                        "strain_type_he": if stehe.is_empty() { serde_json::Value::Null } else { stehe.into() },\n                                    });'
assert content.count(old) == 1, f'strain api body not found (count={content.count(old)})'
content = content.replace(old, new, 1)

with open('src/ui/screens/admin_screen.rs', 'w') as f:
    f.write(content)

print('All strain Hebrew edits applied successfully')
