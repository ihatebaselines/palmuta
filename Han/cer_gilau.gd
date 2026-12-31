extends RefCounted

# A skip can replace the camera environment in its creation frame. Compatibility
# allocates the radiance pair on the render thread. Retain the Sky until that
# first draw has consumed its commands, without retaining its scene or camera.
static func make_sky(resolution):
	var sky=Sky.new()
	sky.radiance_size=resolution
	if DisplayServer.get_name()!="headless":
		RenderingServer.frame_post_draw.connect(func():return sky,CONNECT_ONE_SHOT)
	return sky
