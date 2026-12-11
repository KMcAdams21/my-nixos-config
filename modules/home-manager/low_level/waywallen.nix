# waywallen KDE integration tuning.
#
# The waywallen Plasma wallpaper plugin renders the daemon's DMA-BUF frames
# inside plasmashell. On NVIDIA the Qt scene-graph is more stable with the
# Vulkan RHI backend than EGL/OpenGL (per waywallen-display docs).
{ ... }:

{
  xdg.configFile."systemd/user/plasma-plasmashell.service.d/override.conf".text = ''
    [Service]
    Environment=QSG_RHI_BACKEND=vulkan
  '';
}
