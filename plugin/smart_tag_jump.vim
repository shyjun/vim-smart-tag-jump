if exists('g:loaded_smart_tag_jump')
    finish
endif

let g:loaded_smart_tag_jump = 1

" ----------------------------------------------------------
" Default setting
" ----------------------------------------------------------

if !exists('g:use_smart_tag_jump_keymap')
    let g:use_smart_tag_jump_keymap = 0
endif

" ----------------------------------------------------------
" Save original mappings
" ----------------------------------------------------------

let s:orig_ctrl_close_bracket =
            \ maparg(
            \ '<C-]>',
            \ 'n',
            \ 0,
            \ 1)

let s:orig_ctrl_backslash_s =
            \ maparg(
            \ '<C-\>s',
            \ 'n',
            \ 0,
            \ 1)

" ----------------------------------------------------------
" Command
" ----------------------------------------------------------

command! SmartTagJump call smart_tag_jump#jump('g')

" ----------------------------------------------------------
" Restore helper
" ----------------------------------------------------------

function! s:RestoreMapping(lhs, mapinfo) abort
    if empty(a:mapinfo)
        return
    endif

    execute printf(
                \ 'nnoremap %s %s',
                \ a:lhs,
                \ a:mapinfo.rhs)
endfunction


" ----------------------------------------------------------
" Apply mappings
" ----------------------------------------------------------

function! s:ApplySmartTagJumpKeymap(show_msg) abort
    " Remove mappings first
    silent! nunmap <C-]>
    silent! nunmap <C-\>s

    if g:use_smart_tag_jump_keymap
        " Ctrl+] -> global symbol search (g)
        nnoremap <silent> <C-]>
                    \ :call smart_tag_jump#jump('g')<CR>

        " Ctrl+\ s -> symbol references (s)
        nnoremap <silent> <C-\>s
                    \ :call smart_tag_jump#jump('s')<CR>

        if a:show_msg
            echom 'SmartTagJump mappings enabled'
        endif
    else
        " Restore original behavior

        " Ctrl+] -> native Vim behavior
        silent! nunmap <C-]>

        " Ctrl+\ s -> original cscope_maps.vim mapping
        nnoremap <silent> <C-\>s
                    \ :cs find s
                    \ <C-R>=expand("<cword>")<CR><CR>

        if a:show_msg
            echom 'SmartTagJump mappings disabled'
        endif
    endif
endfunction

" ----------------------------------------------------------
" Public toggle API
" ----------------------------------------------------------

function! UseSmartTagJumpKeymap(enable) abort
    let g:use_smart_tag_jump_keymap =
                \ a:enable ? 1 : 0

    call <SID>ApplySmartTagJumpKeymap(1)
endfunction

" ----------------------------------------------------------
" Apply startup config
" ----------------------------------------------------------

call <SID>ApplySmartTagJumpKeymap(0)
