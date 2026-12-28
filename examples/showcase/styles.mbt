///|
let page : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::Gap, "22px"),
  @css.rule(@css.Property::MinWidth, "0"),
  @css.rule(@css.Property::MarginInline, "auto"),
  @css.rule(@css.Property::MaxWidth, "820px"),
  @css.rule(@css.Property::Padding, "20px"),
  @css.rule(@css.Property::FontFamily, "system-ui,sans-serif"),
  @css.rule(@css.Property::Color, "var(--text)"),
  @css.rule(@css.Property::Background, "var(--soft)"),
])

///|
let comfortable : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::Gap, "24px"),
  @css.rule(@css.Property::MinWidth, "0"),
  @css.rule(@css.Property::Border, "1px solid var(--border)"),
  @css.rule(@css.Property::Padding, "24px"),
  @css.rule(@css.Property::BorderRadius, "16px"),
  @css.rule(@css.Property::Background, "var(--surface)"),
])

///|
let compact : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::Gap, "12px"),
  @css.rule(@css.Property::MinWidth, "0"),
  @css.rule(@css.Property::Border, "1px solid var(--border)"),
  @css.rule(@css.Property::Padding, "12px"),
  @css.rule(@css.Property::BorderRadius, "16px"),
  @css.rule(@css.Property::Background, "var(--surface)"),
])

///|
let row : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "flex"),
  @css.rule(@css.Property::FlexWrap, "wrap"),
  @css.rule(@css.Property::AlignItems, "center"),
  @css.rule(@css.Property::JustifyContent, "space-between"),
  @css.rule(@css.Property::Gap, "12px"),
])

///|
let metric : @css.Style = @css.create([
  @css.rule(@css.Property::FontSize, "32px"),
  @css.rule(@css.Property::FontWeight, "700"),
])

///|
let status : @css.Style = @css.create([
  @css.rule(@css.Property::Color, "var(--accent)"),
  @css.rule(@css.Property::FontWeight, "600"),
])

///|
let input : @css.Style = @css.create([
  @css.rule(@css.Property::Font, "inherit"),
  @css.rule(@css.Property::MinWidth, "0"),
  @css.rule(@css.Property::PaddingInline, "14px"),
  @css.rule(@css.Property::PaddingBlock, "10px"),
  @css.rule(@css.Property::Border, "1px solid var(--control)"),
  @css.rule(@css.Property::BorderRadius, "6px"),
  @css.rule(@css.Property::Color, "var(--text)"),
  @css.rule(@css.Property::Background, "var(--surface)"),
  @css.rule_on(":focus", @css.Property::Outline, "3px solid var(--accent)"),
  @css.rule_on(":focus", @css.Property::OutlineOffset, "3px"),
])

///|
let button : @css.Style = @css.create([
  @css.rule(@css.Property::Font, "inherit"),
  @css.rule(@css.Property::MinWidth, "0"),
  @css.rule(@css.Property::PaddingInline, "14px"),
  @css.rule(@css.Property::PaddingBlock, "10px"),
  @css.rule(@css.Property::Border, "1px solid var(--accent)"),
  @css.rule(@css.Property::BorderRadius, "6px"),
  @css.rule(@css.Property::Color, "var(--surface)"),
  @css.rule(@css.Property::Background, "var(--accent)"),
  @css.rule(@css.Property::MinHeight, "44px"),
  @css.rule(@css.Property::Cursor, "pointer"),
  @css.rule_on(":focus", @css.Property::Outline, "3px solid var(--accent)"),
  @css.rule_on(":focus", @css.Property::OutlineOffset, "3px"),
])

///|
let context : String =
  #|#stack:focus-visible{outline:3px solid var(--accent);outline-offset:3px}
  #|body{margin-block:0px;padding-block:36px}
  #|#mast{display:flex;align-items:center;flex-wrap:wrap;justify-content:space-between;gap:12px}
  #|#mast strong{color:var(--accent);font-size:14px}
  #|h1{margin:6px 0 0;font-size:30px;letter-spacing:-0.03em}
  #|h2{margin:0;font-size:17px}
  #|#mast label,#controls label{display:flex;align-items:center;gap:8px;min-height:44px;cursor:pointer}
  #|#samples{display:grid;gap:16px;min-width:0;grid-template-columns:repeat(auto-fit,minmax(min(100%,320px),1fr));align-items:start}
  #|body:has(#stack:checked) #samples{grid-template-columns:minmax(0,1fr)}
  #|#samples input{max-width:100%;box-sizing:border-box}
  #|#palette{display:grid;gap:20px;min-width:0;border:1px solid var(--border);padding:20px;border-radius:16px;background:var(--surface)}
  #|#swatches{display:grid;gap:12px;min-width:0;grid-template-columns:repeat(auto-fit,minmax(min(100%,104px),1fr))}
  #|#swatches>span{display:grid;gap:6px;min-width:0;font-size:13px}
  #|#swatches>span>span{height:42px;border-radius:6px;border:1px solid var(--border)}
  #|#controls{background:var(--surface);border:1px solid var(--border);border-radius:16px;padding:20px}
  #|#controls>summary{font-weight:600;cursor:pointer}
  #|#controls>div{display:flex;align-items:center;flex-wrap:wrap;justify-content:space-between;gap:16px;padding-top:16px}
  #|#controls button:disabled{font:inherit;min-width:0;padding-inline:14px;padding-block:10px;border:1px solid var(--control);border-radius:6px;color:var(--text);background:var(--surface)}
  #|#controls button:disabled:focus{outline:3px solid var(--accent);outline-offset:3px}
  #|#controls button:disabled{min-height:44px;color:var(--surface);background:var(--accent);border-color:var(--accent);cursor:pointer;color:var(--muted);background:var(--soft);border-color:var(--border);cursor:not-allowed}
  #|#color-page{background:var(--page)}
  #|#color-surface{background:var(--surface)}
  #|#color-text{background:var(--text)}
  #|#color-sub{background:var(--sub)}
  #|#color-muted{background:var(--muted)}
  #|#color-border{background:var(--border)}
  #|#color-grid{background:var(--grid)}
  #|#color-soft{background:var(--soft)}
  #|#color-accent{background:var(--accent)}
  #|#color-secondary{background:var(--secondary)}
  #|#color-positive{background:var(--positive)}
  #|#color-control{background:var(--control)}
  #|#color-track{background:var(--track)}
  #|#color-dots{background:var(--dots)}
  #|#color-glow{background:var(--glow)}
  #|#color-warn{background:var(--warn)}
  #|#color-negative{background:var(--negative)}
