///|
using @css {type Style}

///|
let base : Style = [Display(Flex), Padding([Px(12)])]

///|
pub let panel : Style = [..base, PaddingLeft(Px(16)), Hover([Padding([Px(8)])])]
