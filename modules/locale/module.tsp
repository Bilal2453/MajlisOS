import "@typespec/json-schema";
using TypeSpec.JsonSchema;

@jsonSchema("/modules/locale-latest.json")
model LocaleModuleLatest {
  ...LocaleModuleV1;
}

model LocaleConfig {
  lang: string;
  language?: string;
  lc_ctype?: string;
  lc_numeric?: string;
  lc_time?: string;
  lc_collate?: string;
  lc_monetary?: string;
  lc_messages?: string;
  lc_paper?: string;
  lc_name?: string;
  lc_address?: string;
  lc_telephone?: string;
  lc_measurement?: string;
  lc_identification?: string;
}

model KeyboardLayoutEntry {
  name: string;
  variant?: string;
}

model X11KeyboardConfig {
  layouts: KeyboardLayoutEntry[];
  model?: string;
  options?: string;
}

@jsonSchema("/modules/locale-v1.json")
model LocaleModuleV1 {
  type: "locale" | "locale@v1" | "locale@latest";

  timezone?: string;

  locale?: LocaleConfig;

  x11_keyboard?: X11KeyboardConfig;
}
