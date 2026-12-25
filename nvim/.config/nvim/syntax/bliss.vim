if exists("b:current_syntax")
  finish
endif

" Any name, e.g. add5 (also stops the 5 from looking like a number)
syntax match blissSymbol /[^ \t()\[\]";]\+/

" The first thing in a list is a function call, e.g. (println ...)
syntax match blissFunction /(\@1<=[^ \t()\[\]";]\+/
syntax match blissIntrinsic /(\@1<=@[^ \t()\[\]";]\+/

syntax match blissKeyword /(\@1<=\%(mod\|do\|def\|fn\|let\|if\|cond\|and\|or\|not\)\ze\%([ \t()\[\]";]\|$\)/
syntax match blissKeyword /\[\@1<=else\ze\%([ \t()\[\]";]\|$\)/
syntax match blissOperator '\%(|>\|[<>!]\?=\|[-+*/%<>]\)\ze\%([ \t()\[\]";]\|$\)'

syntax match blissConstant /\%(true\|false\|nil\)\ze\%([ \t()\[\]";]\|$\)/
syntax match blissNumber /-\?\d\+\%(\.\d\+\)\?\ze\%([ \t()\[\]";]\|$\)/
syntax region blissString start=/"/ skip=/\\./ end=/"/
syntax match blissComment /;.*/

" Rainbow brackets, each level contains the next one
syntax cluster blissCode contains=blissSymbol,blissFunction,blissIntrinsic,blissKeyword,blissOperator,blissConstant,blissNumber,blissString,blissComment
syntax region blissLevel1 matchgroup=MiniIconsYellow start=/[(\[]/ end=/[)\]]/ contains=@blissCode,blissLevel2
syntax region blissLevel2 matchgroup=MiniIconsPurple start=/[(\[]/ end=/[)\]]/ contained contains=@blissCode,blissLevel3
syntax region blissLevel3 matchgroup=MiniIconsGreen start=/[(\[]/ end=/[)\]]/ contained contains=@blissCode,blissLevel4
syntax region blissLevel4 matchgroup=MiniIconsCyan start=/[(\[]/ end=/[)\]]/ contained contains=@blissCode,blissLevel5
syntax region blissLevel5 matchgroup=MiniIconsRed start=/[(\[]/ end=/[)\]]/ contained contains=@blissCode,blissLevel1
syntax sync fromstart

highlight default link blissFunction Function
highlight default link blissIntrinsic @function.builtin
highlight default link blissKeyword Define
highlight default link blissOperator Operator
highlight default link blissConstant Constant
highlight default link blissNumber Number
highlight default link blissString String
highlight default link blissComment Comment

let b:current_syntax = "bliss"
