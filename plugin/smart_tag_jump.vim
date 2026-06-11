if exists('g:loaded_smart_tag_jump')
    finish
endif

let g:loaded_smart_tag_jump = 1

" ----------------------------------------------------------
" Default settings
" ----------------------------------------------------------

if !exists('g:smart_tag_jump_map_default')
    let g:smart_tag_jump_map_default = 0
endif

if !exists('g:smart_tag_jump_fzf_options')
    let g:smart_tag_jump_fzf_options =
                \ '--height=40% --layout=reverse --border'
endif

" ----------------------------------------------------------
" Commands
" ----------------------------------------------------------

command! SmartTagJump call smart_tag_jump#jump()

" ----------------------------------------------------------
" Optional default mapping
" ----------------------------------------------------------

if g:smart_tag_jump_map_default
    nnoremap <silent> <C-]> :SmartTagJump<CR>
endif