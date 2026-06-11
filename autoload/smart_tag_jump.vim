function! smart_tag_jump#jump() abort
    let l:word = expand('<cword>')

    if empty(l:word)
        echo 'No word under cursor'
        return
    endif

    let l:tags = taglist(l:word)

    if empty(l:tags)
        echo 'No tags found: ' . l:word
        return
    endif

    " Single match -> jump directly
    if len(l:tags) == 1
        call smart_tag_jump#open_tag(l:tags[0])
        return
    endif

    " Cache tags for sink callback
    let g:smart_tag_jump_tags = l:tags

    let l:choices = []

    for idx in range(len(l:tags))
        let l:tag = l:tags[idx]

        let l:file =
                    \ fnamemodify(
                    \ l:tag.filename,
                    \ ':t')

        let l:context =
                    \ smart_tag_jump#get_context(
                    \ l:tag)

        call add(
                    \ l:choices,
                    \ printf(
                    \ '%d|%-25s|%s',
                    \ idx,
                    \ l:file,
                    \ l:context
                    \ )
                    \ )
    endfor

    call fzf#run(fzf#wrap({
                \ 'source': l:choices,
                \ 'sink*': function(
                \ 'smart_tag_jump#sink'),
                \ 'options':
                \ '--height=40% ' .
                \ '--layout=reverse ' .
                \ '--border ' .
                \ '--delimiter="|" ' .
                \ '--with-nth=2..'
                \ }))
endfunction


function! smart_tag_jump#get_context(tag) abort
    if a:tag.cmd =~ '^\d\+$'
        let l:lnum = str2nr(a:tag.cmd)
    else
        let l:pattern =
                    \ substitute(
                    \ a:tag.cmd,
                    \ '^/\^',
                    \ '',
                    \ '')

        let l:pattern =
                    \ substitute(
                    \ l:pattern,
                    \ '\$/$',
                    \ '',
                    \ '')

        let l:lines =
                    \ readfile(
                    \ a:tag.filename)

        for idx in range(len(l:lines))
            if l:lines[idx] =~ l:pattern
                return trim(l:lines[idx])
            endif
        endfor

        return '[context unavailable]'
    endif

    let l:lines =
                \ readfile(
                \ a:tag.filename)

    if l:lnum <= len(l:lines)
        return trim(l:lines[l:lnum - 1])
    endif

    return '[context unavailable]'
endfunction


function! smart_tag_jump#sink(lines) abort
    if empty(a:lines)
        return
    endif

    let l:selected = a:lines[0]

    let l:idx =
                \ str2nr(
                \ split(
                \ l:selected,
                \ '|')[0])

    call smart_tag_jump#open_tag(
                \ g:smart_tag_jump_tags[
                \ l:idx])
endfunction

function! smart_tag_jump#open_tag(tag) abort
    " Save current location in tag stack
    let l:item = {
                \ 'tagname': a:tag.name,
                \ 'from': getcurpos()
                \ }

    call settagstack(win_getid(), {
                \ 'items': [l:item]
                \ }, 'a')

    " Open file
    execute 'edit '
                \ fnameescape(
                \ a:tag.filename)

    " Jump to exact location
    if a:tag.cmd =~ '^\d\+$'
        execute a:tag.cmd
    else
        let l:pattern =
                    \ substitute(
                    \ a:tag.cmd,
                    \ '^/\^',
                    \ '',
                    \ '')

        let l:pattern =
                    \ substitute(
                    \ l:pattern,
                    \ '\$/$',
                    \ '',
                    \ '')

        call search(
                    \ l:pattern,
                    \ 'cw')
    endif

    normal! zz
endfunction
