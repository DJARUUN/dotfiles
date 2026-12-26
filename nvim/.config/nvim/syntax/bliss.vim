if exists("b:current_syntax")
  finish
endif

" Any name, e.g. add5 (also stops the 5 from looking like a number)
syntax match blissSymbol /[^ \t()\[\]";]\+/

" The first thing in a list is a function call, e.g. (println ...)
syntax match blissFunction /(\@1<=[^ \t()\[\]";]\+/ contains=blissModule
syntax match blissIntrinsic /(\@1<=@[^ \t()\[\]";]\+/

" The module in front of a name, e.g. the list in list/reverse
syntax match blissModule '[^ \t()\[\]";/]\+\ze/' contained nextgroup=blissSlash
syntax match blissSlash '/' contained

" The name being defined, e.g. (mod math ...), (def add ...) and (let x ...)
syntax match blissModule /\%((mod \+\)\@<=[^ \t()\[\]";]\+/
syntax match blissFunction /\%((def \+\)\@<=[^ \t()\[\]";]\+/
syntax match blissVariable /\%((let \+\)\@<=[^ \t()\[\]";]\+/

syntax match blissKeyword /(\@1<=\%(mod\|do\|def\|fn\|let\|if\|cond\|and\|or\|not\)\ze\%([ \t()\[\]";]\|$\)/
syntax match blissKeyword /\[\@1<=else\ze\%([ \t()\[\]";]\|$\)/
syntax match blissOperator '\%(|>\|[<>!]\?=\|[-+*/%<>]\)\ze\%([ \t()\[\]";]\|$\)'

syntax match blissConstant /\%(true\|false\|nil\)\ze\%([ \t()\[\]";]\|$\)/
syntax match blissNumber /-\?\d\+\%(\.\d\+\)\?\ze\%([ \t()\[\]";]\|$\)/
syntax region blissString start=/"/ skip=/\\./ end=/"/
syntax match blissComment /;.*/
syntax match blissError /[)\]]/
syntax region blissList matchgroup=blissParen start=/(/ end=/)/ contains=TOP
syntax region blissList matchgroup=blissParen start=/\[/ end=/\]/ contains=TOP

syntax sync fromstart

highlight! default link blissFunction Function
highlight! default link blissIntrinsic SpecialChar
highlight! default link blissModule @module
highlight! default link blissSlash Delimiter
highlight! default link blissVariable Identifier
highlight! default link blissKeyword Define
highlight! default link blissOperator Operator
highlight! default link blissConstant Constant
highlight! default link blissNumber Number
highlight! default link blissString String
highlight! default link blissComment Comment
highlight! default link blissError Error
highlight! default link blissParen LineNr

let b:current_syntax = "bliss"
