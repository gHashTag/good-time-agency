with open('src/ui/screens/admin_screen.rs', 'r') as f:
    lines = f.readlines()

# Find the exact lines we need to modify
for i, line in enumerate(lines):
    if 'let ne = name_en(); let de = description_en(); let ee = effect_en();' in line:
        print(f'Line {i+1}: {repr(line[:80])}')

# Read the exact content around lines 1061-1079
for i in range(1058, 1080):
    if i < len(lines):
        print(f'{i+1}: {repr(lines[i][:100])}')
