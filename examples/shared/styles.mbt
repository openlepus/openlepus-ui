///|
using @css {type Style}

///|
pub let hidden : Style = [Display(None)]

///|
pub let caption : Style = [FontSize(Px(13)), Color(@theme.sub)]

///|
pub fn grid(gap : Int32) -> Style {
  [Display(Grid), Gap([Px(gap)]), MinWidth(Zero)]
}
