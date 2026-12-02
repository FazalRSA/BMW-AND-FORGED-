"""Runs a bpy script with its own arguments inside the Blender binary, for a container without the bpy wheel:

    blender -b -P scripts/prerender/blender_run.py -- scripts/prerender/render_car.py <its arguments>

(Blender's Python needs Pillow for the tyre lettering: <blender>/5.3/python/bin/python3.13 -m pip install pillow.)
"""
import runpy, sys

try:
    sys.argv = sys.argv[sys.argv.index('--') + 1:]
except ValueError:
    sys.exit('usage: blender -b -P blender_run.py -- <script.py> [arguments]')
if not sys.argv:
    sys.exit('usage: blender -b -P blender_run.py -- <script.py> [arguments]')
try:
    runpy.run_path(sys.argv[0], run_name='__main__')
except OSError as e:   # the script itself is missing or unreadable; its own errors keep their tracebacks
    if getattr(e, 'filename', None) == sys.argv[0]:
        sys.exit(f'blender_run.py: cannot run {sys.argv[0]}: {e.strerror}')
    raise
