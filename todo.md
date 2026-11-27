# Setup home studio
# Constraints
- Low latency
- Running on Linux
- HW limit: External audio driver Focusrite Scarlett Solo dated: 2019.07.

## Install licensed Ableton on Linux environment
- Get Wine 
- evaluate audio subsystem to reach best latency (PipeWire, JACK, WinASIO)
- [ ] Explore and decide on a safe, low-friction workflow for recurring Ableton/Wine crash analysis:
	- Compare a manual on-demand script or VS Code task with post-crash launcher automation.
	- Include bounded, read-only discovery of Live Reports and wrapper logs.
	- Choose the workflow before changing launcher or Wine configuration.