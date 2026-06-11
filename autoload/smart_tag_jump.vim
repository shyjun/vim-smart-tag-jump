function! smart_tag_jump#jump() abort
    let l:word = expand('<cword>')

    if empty(l:word)
        echo "No word under cursor"
        return
    endif

    let l:tags = taglist('^' . l:word . '$')

    if empty(l:tags)
        echohl ErrorMsg
        echo 'Tag not found: ' . l:word
        echohl None
        return
    endif

    " ------------------------------------------------------
    " Single match -> jump directly
    " ------------------------------------------------------
    if len(l:tags) == 1
        call smart_tag_jump#open_tag(l:tags[0])
        return
    endif

    " ------------------------------------------------------
    " Multiple matches -> fzf selector
    " ------------------------------------------------------
    let l:choices = []

    for idx in range(len(l:tags))
        let l:tag = l:tags[idx]

        let l:file =
                    \ fnamemodify(l:tag.filename, ':t')

        let l:line =
                    \ l:tag.cmd =~ '^\d\+$'
                    \ ? l:tag.cmd
                    \ : '?'

        call add(
                    \ l:choices,
                    \ printf(
                    \ '%d|%-30s|line %-6s|%s',
                    \ idx,
                    \ l:file,
                    \ l:line,
                    \ l:tag.name
                    \ )
                    \ )
    endfor

    let l:selected = systemlist(
                \ 'fzf ' .
                \ g:smart_tag_jump_fzf_options,
                \ l:choices
                \ )

    if empty(l:selected)
        return
    endif

    let l:idx =
                \ str2nr(split(
                \ l:selected[0],
                \ '|')[0])

    call smart_tag_jump#open_tag(
                \ l:tags[l:idx])
endfunction


function! smart_tag_jump#open_tag(tag) abort
    execute 'edit '
                \ . fnameescape(
                \ a:tag.filename)

    if a:tag.cmd =~ '^\d\+$'
        execute a:tag.cmd
    endif

    normal! zz
endfunction