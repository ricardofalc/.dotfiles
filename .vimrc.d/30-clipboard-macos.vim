" Copy yanks to the macOS clipboard, but leave deletes and changes alone.
if has('mac') && has('clipboard') && exists('##TextYankPost')
  augroup MacOSYankClipboard
    autocmd!
    autocmd TextYankPost * if v:event.operator ==# 'y' && v:event.regname !=# '*' | call setreg('*', v:event.regcontents, v:event.regtype) | endif
  augroup END
endif
