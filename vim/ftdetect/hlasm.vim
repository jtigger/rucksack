" IBM High Level Assembler (HLASM) sources in the s370-play workspace.
" Scoped to that directory so other .asm files keep Vim's default (x86) detection.
" `set filetype` so this overrides Vim's built-in *.asm/*.mac guess.
" `cc` sets color columns to delineate sections
autocmd BufRead,BufNewFile */s370-play/*.asm,*/s370-play/*.mac set filetype=hlasm et cc=10,16,72,80
