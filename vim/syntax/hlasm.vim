" Vim syntax file
" Language:  IBM High Level Assembler (HLASM)
"
" A statement is read left to right as fields separated by blanks:
"   name  operation  operands  remarks
" Each field's match hands off to the next via `nextgroup`.

if exists('b:current_syntax')
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

syn case ignore

" -- fields ---------------------------------------------------------------
" name: starts in column 1 (label, &variable symbol, or .sequence symbol)
syn match hlasmName      /^[^ *]\S*/          nextgroup=hlasmOp skipwhite contains=hlasmVar,hlasmSeqSym
" no name: leading blanks, then the operation
syn match hlasmLead      /^\s\+\ze\S/         nextgroup=hlasmOp
" operation: machine instruction, assembler instruction, or macro call
syn match hlasmOp        /\S\+/     contained nextgroup=hlasmOperands skipwhite contains=hlasmDirective,hlasmVar
" operands: run to the first blank outside quotes and parentheses
"   (L'SYM and friends are attribute references, not the start of a string;
"    blanks are allowed inside parentheses, e.g. AIF (&A GT 0).SEQ — one level of nesting)
syn match hlasmOperands  /\%([LTKNDIOS]'[A-Za-z@#$_&]\|'[^']*'\|([^()]*\%(([^()]*)[^()]*\)*)\|[^ ']\)\+/ contained
      \ nextgroup=hlasmRemark skipwhite
      \ contains=hlasmString,hlasmAttr,hlasmNumber,hlasmVar,hlasmSeqSym,hlasmLiteral
" remarks: everything after the operands
syn match hlasmRemark    /.*/       contained

" -- inside operands -------------------------------------------------------
" constants and self-defining terms: X'FF', C'TEXT', CL8'TEXT', B'0011', 'TEXT'
syn match hlasmString    /\%(\<[A-Z]\{1,2}\%(L\d\+\)\=\)\='[^']*'/   contained contains=hlasmVar
syn match hlasmAttr      /\<[LTKNDIOS]'\ze[A-Za-z@#$_&]/             contained
syn match hlasmNumber    /\<\d\+\>/                                  contained
syn match hlasmLiteral   /=/                                         contained
syn match hlasmVar       /&[A-Za-z@#$_][A-Za-z0-9@#$_]*/             contained
syn match hlasmSeqSym    /\.[A-Za-z@#$_][A-Za-z0-9@#$_]*/            contained

" assembler instructions, macro definition, and conditional assembly
syn keyword hlasmDirective contained
      \ ACONTROL ACTR ADATA AEJECT AGO AIF AINSERT ALIAS AMODE ANOP AREAD ASPACE
      \ CATTR CCW CCW0 CCW1 CEJECT CNOP COM COPY CSECT CXD DC DROP DS DSECT DXD
      \ EJECT END ENTRY EQU EXITCTL EXTRN GBLA GBLB GBLC ICTL ISEQ LCLA LCLB LCLC
      \ LOCTR LTORG MACRO MEND MEXIT MHELP MNOTE OPSYN ORG POP PRINT PUNCH PUSH
      \ REPRO RMODE RSECT SETA SETAF SETB SETC SETCF SPACE START TITLE USING
      \ WXTRN XATTR

" -- comment lines (defined last so they win over hlasmName in column 1) ------
"   '*'  comment that appears in the listing
"   '.*' macro-internal comment that does not
syn match hlasmComment   /^\.\=\*.*$/ contains=@Spell

" -- colors ------------------------------------------------------------------
hi def link hlasmComment   Comment
hi def link hlasmRemark    Comment
hi def link hlasmName      Identifier
hi def link hlasmOp        Statement
hi def link hlasmDirective PreProc
hi def link hlasmString    String
hi def link hlasmNumber    Number
hi def link hlasmAttr      Special
hi def link hlasmLiteral   Special
hi def link hlasmVar       Type
hi def link hlasmSeqSym    Label

let b:current_syntax = 'hlasm'

let &cpo = s:cpo_save
unlet s:cpo_save
