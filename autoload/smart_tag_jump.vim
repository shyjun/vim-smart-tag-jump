function! smart_tag_jump#jump(mode) abort
    let l:word = expand('<cword>')

    if empty(l:word)
        echo 'No word under cursor'
        return
    endif

    " Save current quickfix
    let l:old_qf = getqflist()

    " Save current cscopequickfix
    let l:old_csqf = &cscopequickfix

    try
        " Open temporary hidden buffer
        noautocmd keepalt keepjumps aboveleft new

        setlocal buftype=nofile
        setlocal bufhidden=wipe
        setlocal noswapfile

        " Route cscope g to quickfix
        execute 'set cscopequickfix=' . a:mode . '-'

        " Run search INSIDE temp window
        silent! execute
            \ 'cs find ' .
            \ a:mode .
            \ ' ' .
            \ l:word

        " Collect results
        let l:qf = getqflist()

    finally
        " Close temp window
        silent! close

        " Restore state
        let &cscopequickfix = l:old_csqf
        call setqflist(l:old_qf)
    endtry

    if empty(l:qf)
        echo 'No matches found: ' . l:word
        return
    endif

    " Single match -> direct jump
    if len(l:qf) == 1
        call smart_tag_jump#open_qf(l:qf[0])
        return
    endif

    " Save globally for sink callback
    let g:smart_tag_jump_qf = l:qf

    let l:choices = []

    for idx in range(len(l:qf))
        let l:item = l:qf[idx]

        let l:file =
                    \ bufname(
                    \ l:item.bufnr)

        let l:text =
                    \ get(
                    \ l:item,
                    \ 'text',
                    \ '[context unavailable]')

        call add(
                    \ l:choices,
                    \ printf(
                    \ "%d\t%s\t%s",
                    \ idx,
                    \ l:file,
                    \ l:text
                    \ )
                    \ )
    endfor

    call fzf#run(fzf#wrap({
                \ 'source': l:choices,
                \ 'sink*':
                \ function(
                \ 'smart_tag_jump#sink'),
                \ 'down': '45%',
                \ 'options':
                \ '--layout=reverse ' .
                \ '--border ' .
                \ '--bind="j:down,k:up,ctrl-d:half-page-down,ctrl-u:half-page-up,g:first,G:last" ' .
                \ '--delimiter="\t" ' .
                \ '--with-nth=2 ' .
                \ '--preview "echo {3}" ' .
                \ '--preview-window=down:4:wrap:border-top'
                \ }))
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
                \ "\t")[0])

    call smart_tag_jump#open_qf(
                \ g:smart_tag_jump_qf[
                \ l:idx])
endfunction


function! smart_tag_jump#open_qf(item) abort
    " Push tag stack so Ctrl+t works
    call settagstack(
                \ win_getid(),
                \ {
                \ 'items': [{
                \ 'tagname':
                \ expand('<cword>'),
                \ 'from':
                \ getcurpos()
                \ }]
                \ },
                \ 'a')

    execute 'edit '
                \ fnameescape(
                \ bufname(
                \ a:item.bufnr))

    execute a:item.lnum

    normal! zz
endfunction
