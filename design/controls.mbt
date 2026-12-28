///|
pub let file_rules : String =
  #|.ui-file-transfer>span{font-size:13px;color:var(--sub)}
  #|.ui-file-transfer>progress,.ui-file-picker>input{width:100%;min-width:0px}
  #|.ui-file-picker>span{font-size:14px;color:var(--sub);max-width:100%;overflow-wrap:anywhere}
  #|.ui-file-picker>span[id]{font-weight:600;color:var(--accent)}
  #|.ui-file-picker:has(input:enabled):hover,.ui-file-picker:focus-within{border-color:var(--accent);background:var(--soft)}
  #|.ui-file-picker:has(input:enabled)[data-drag="over"]{border-style:solid;border-color:var(--accent);background:var(--soft);outline:2px solid var(--accent);outline-offset:2px}
  #|.ui-file-picker:has(input:disabled){opacity:0.65}
  #|.ui-file-picker>input{position:absolute;inset:0px;height:100%;opacity:0;cursor:pointer}
  #|.ui-file-picker>input:disabled{cursor:default}
