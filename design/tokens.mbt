///|
pub let colors : Array[String] = [
  "page", "surface", "text", "sub", "muted", "border", "grid", "soft", "accent",
  "secondary", "positive", "control", "track", "dots", "glow", "warn", "negative",
]

///|
pub let theme : String =
  #|:root{color-scheme:light;--page:#ffffff;--surface:#ffffff;--text:#111b31;--sub:#44536d;--muted:#596980;--border:#dce3ee;--grid:#dce5f1;--soft:#f2f6fb;--accent:#3543e9;--secondary:#007e78;--positive:#007555;--control:#7f90a7;--track:#c2cfef;--dots:#acbee4;--glow:#e7edff;--warn:#914206;--negative:#fff4df}
  #|@media (prefers-color-scheme:dark){:root:not([data-theme]){color-scheme:dark;--page:#0b101a;--surface:#101925;--text:#edf3ff;--sub:#b9c7de;--muted:#9cacc4;--border:#29364a;--grid:#2b394f;--soft:#192638;--accent:#95adff;--secondary:#47dfc4;--positive:#57e4ae;--control:#657a98;--track:#435579;--dots:#465f8e;--glow:#17284a;--warn:#ffc482;--negative:#342617}
  #|}
  #|:root[data-theme=dark]{color-scheme:dark;--page:#0b101a;--surface:#101925;--text:#edf3ff;--sub:#b9c7de;--muted:#9cacc4;--border:#29364a;--grid:#2b394f;--soft:#192638;--accent:#95adff;--secondary:#47dfc4;--positive:#57e4ae;--control:#657a98;--track:#435579;--dots:#465f8e;--glow:#17284a;--warn:#ffc482;--negative:#342617}
