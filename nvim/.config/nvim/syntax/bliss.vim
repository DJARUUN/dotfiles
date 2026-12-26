if exists("b:current_syntax")
  finish
endif

" Defines the highlight names based on regexes and keywords

" Characters allowed in names: everything except spaces and ( ) [ ] " ;
" This is what \k, < and > mean in the patterns below
syntax iskeyword 33,35-39,42-58,60-90,92,94-126,128-255

" Add new special forms, operators and constants here
syntax keyword blissKeyword mod do def fn let if cond else and or not
syntax keyword blissOperator + - * / % = != < > <= >= \|>
syntax keyword blissConstant true false nil

" Any name, e.g. add5
syntax match blissSymbol /\v\k+/
syntax match blissNumber /\v<-?\d+(\.\d+)?>/

" First in a list, e.g. (println ...), (list/map ...) and (@list/map ...)
syntax match blissFunction /\v\(@1<=\k+/ contains=blissModule
syntax match blissIntrinsic /\v\(@1<=\@\k+/
syntax match blissModule /\v\k{-1,}\ze\// contained nextgroup=blissSlash
syntax match blissSlash /\// contained

" The name being defined, e.g. (mod math ...), (def add ...) and (let x ...)
syntax match blissModule /\v(\(mod )@5<=\k+/
syntax match blissFunction /\v(\(def )@5<=\k+/
syntax match blissVariable /\v(\(let )@5<=\k+/

" Also ends at the end of the line, so an unclosed string doesn't color the whole file
syntax region blissString start=/"/ skip=/\\./ end=/"/ end=/$/
syntax match blissComment /;.*/

" Closing brackets without an opening one are errors
syntax match blissError /[)\]]/
syntax region blissList matchgroup=blissParen start=/(/ end=/)/ contains=TOP
syntax region blissList matchgroup=blissParen start=/\[/ end=/\]/ contains=TOP

syntax sync fromstart

" Links the highlight names to highlight colors

highlight! default link blissKeyword Define
highlight! default link blissOperator Operator
highlight! default link blissConstant Constant

highlight! default link blissSymbol NONE
highlight! default link blissNumber Number

highlight! default link blissFunction Function
highlight! default link blissIntrinsic SpecialChar
highlight! default link blissModule @module
highlight! default link blissSlash Delimiter

highlight! default link blissVariable Identifier

highlight! default link blissString String
highlight! default link blissComment Comment

highlight! default link blissError Error
highlight! default link blissParen LineNr

let b:current_syntax = "bliss"
