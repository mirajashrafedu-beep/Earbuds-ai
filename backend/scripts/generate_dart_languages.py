"""Generate mobile-app supported_languages.dart from languages_data.json."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
data = json.loads((ROOT / "backend" / "app" / "languages_data.json").read_text(encoding="utf-8"))

out = ROOT / "mobile-app" / "lib" / "core" / "constants" / "supported_languages.dart"
lines = [
    "import 'package:translation_earbuds/models/language_model.dart';",
    "",
    f"/// All languages supported by Google Translate ({len(data)}+).",
    "class SupportedLanguages {",
    f"  static const int count = {len(data)};",
    "  static const List<Map<String, String>> all = [",
]
for item in data:
    name = item["name"].replace("'", "\\'")
    lines.append(f"    {{'code': '{item['code']}', 'name': '{name}'}},")
lines += [
    "  ];",
    "",
    "  static List<LanguageModel> asModels() {",
    "    return all",
    "        .map((item) => LanguageModel(code: item['code']!, name: item['name']!))",
    "        .toList();",
    "  }",
    "}",
    "",
]
out.write_text("\n".join(lines), encoding="utf-8")
print(f"Wrote {len(data)} languages to {out}")
