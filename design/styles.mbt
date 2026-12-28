///|
pub let actions : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "flex"),
  @css.rule(@css.Property::AlignItems, "center"),
])

///|
pub let split_row : @css.Style = @css.compose([
  actions,
  @css.create([
    @css.rule(@css.Property::JustifyContent, "space-between"),
    @css.rule(@css.Property::Gap, "8px"),
  ]),
])

///|
pub let scope_hint : @css.Style = @css.compose([
  actions,
  @css.create([
    @css.rule(@css.Property::Gap, "6px"),
    @css.rule(@css.Property::FontSize, "13px"),
    @css.rule(@css.Property::Color, "var(--sub)"),
  ]),
])

///|
pub let icon : @css.Style = @css.create([
  @css.rule(@css.Property::Width, "19px"),
  @css.rule(@css.Property::Height, "19px"),
  @css.rule(@css.Property::Stroke, "currentColor"),
  @css.rule(@css.Property::Fill, "none"),
  @css.rule(@css.Property::StrokeWidth, "1.85"),
  @css.rule(@css.Property::StrokeLinecap, "round"),
  @css.rule(@css.Property::StrokeLinejoin, "round"),
  @css.rule(@css.Property::FlexShrink, "0"),
])

///|
pub let separator : @css.Style = @css.create([
  @css.rule(@css.Property::Height, "18px"),
  @css.rule(@css.Property::Width, "1px"),
  @css.rule(@css.Property::Background, "var(--border)"),
  @css.rule(@css.Property::Margin, "0px 8px 0px 16px"),
])

///|
pub let icon_control : @css.Style = @css.create([
  @css.rule(@css.Property::Width, "44px"),
  @css.rule(@css.Property::Height, "44px"),
  @css.rule(@css.Property::Color, "var(--sub)"),
])

///|
pub let card : @css.Style = @css.create([
  @css.rule(@css.Property::MinWidth, "0px"),
  @css.rule(@css.Property::Padding, "20px 0px"),
])

///|
pub let metric : @css.Style = @css.create([
  @css.rule(@css.Property::FontSize, "22px"),
  @css.rule(@css.Property::FontWeight, "630"),
  @css.rule(@css.Property::LetterSpacing, "-0.03em"),
  @css.rule(@css.Property::OverflowWrap, "anywhere"),
])

///|
pub let settings_panel : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::Gap, "4px"),
  @css.rule(@css.Property::Padding, "10px 0px"),
])

///|
pub let disclosure : @css.Style = @css.create([
  @css.rule(@css.Property::Gap, "4px"),
  @css.rule(@css.Property::FontSize, "14px"),
  @css.rule(@css.Property::Padding, "0px 4px"),
])

///|
pub let editor_panel : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::Gap, "12px"),
  @css.rule(@css.Property::Padding, "10px 0px"),
  @css.rule(@css.Property::MinWidth, "0px"),
])

///|
pub let form_grid : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::GridTemplateColumns, "repeat(2,minmax(0,1fr))"),
  @css.rule(@css.Property::Gap, "10px"),
])

///|
pub let operation_status : @css.Style = @css.create([
  @css.rule(@css.Property::WhiteSpace, "pre-line"),
  @css.rule(@css.Property::BorderInlineStart, "3px solid var(--accent)"),
  @css.rule(@css.Property::Padding, "4px 10px"),
  @css.rule(@css.Property::FontSize, "14px"),
  @css.rule(@css.Property::LineHeight, "1.6"),
  @css.rule(@css.Property::OverflowWrap, "anywhere"),
])

///|
pub let action_grid : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::GridTemplateColumns, "repeat(2,minmax(0,1fr))"),
  @css.rule(@css.Property::Gap, "4px 8px"),
])

///|
pub let table_region : @css.Style = @css.create([
  @css.rule(@css.Property::MaxHeight, "min(24rem,50vh)"),
  @css.rule(@css.Property::Overflow, "auto"),
  @css.rule(@css.Property::Font, "12px/1.5 monospace"),
])

///|
pub let file_transfer : @css.Style = @css.create([
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::Gap, "6px"),
  @css.rule(@css.Property::MinWidth, "0px"),
  @css.rule(@css.Property::OverflowWrap, "anywhere"),
])

///|
pub let file_picker : @css.Style = @css.create([
  @css.rule(@css.Property::Position, "relative"),
  @css.rule(@css.Property::Display, "grid"),
  @css.rule(@css.Property::JustifyItems, "center"),
  @css.rule(@css.Property::AlignContent, "center"),
  @css.rule(@css.Property::TextAlign, "center"),
  @css.rule(@css.Property::Gap, "6px"),
  @css.rule(@css.Property::MinHeight, "152px"),
  @css.rule(@css.Property::Padding, "18px 12px"),
  @css.rule(@css.Property::Border, "2px dashed var(--control)"),
  @css.rule(@css.Property::BorderRadius, "12px"),
  @css.rule(@css.Property::Background, "var(--surface)"),
  @css.rule(@css.Property::Color, "var(--accent)"),
  @css.rule(@css.Property::MinWidth, "0px"),
])

///|
pub let pagination : @css.Style = action_grid

///|
pub fn stack(space : Int32) -> @css.Style {
  @css.create([
    @css.rule(@css.Property::Display, "grid"),
    @css.rule(@css.Property::Gap, space.to_string() + "px"),
    @css.rule(@css.Property::MinWidth, "0"),
  ])
}
