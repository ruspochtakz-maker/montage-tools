"""Minimal `blender -b [file.blend] [--python f | --python-expr s] [-- args]` on top of the bpy module."""
import sys, runpy, traceback
argv = sys.argv[1:]; sys.argv = ['blender'] + argv
import bpy
if '--version' in argv or '-v' in argv: print('Blender', bpy.app.version_string); sys.exit()
own = argv[:argv.index('--')] if '--' in argv else argv
i = 0
def run(fn):
    try: fn()
    except SystemExit: raise
    except BaseException:
        traceback.print_exc(); sys.exit(1)
while i < len(own):
    a = own[i]
    if a in ('-P', '--python'): i += 1; p = own[i]; run(lambda: runpy.run_path(p, run_name='__main__'))
    elif a == '--python-expr': i += 1; s = own[i]; run(lambda: exec(s, {'__name__': '__main__'}))
    elif a in ('--python-exit-code', '-t', '--threads'): i += 1
    elif a in ('-b', '--background', '--factory-startup', '-noaudio', '-y', '--enable-autoexec'): pass
    elif not a.startswith('-'): bpy.ops.wm.open_mainfile(filepath=a)
    else: sys.exit(f'blender5: option {a} is not supported by this wrapper')
    i += 1
