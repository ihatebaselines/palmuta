extends SceneTree

func _init() -> void:
    call_deferred("check")

func check() -> void:
    var scene = load("res://Decor/Duel.tscn").instantiate()
    root.add_child(scene)
    await process_frame
    var a = scene.get_node("Purcar")
    a.stop()
    print("GODOT ",a.get_aabb(), " plane ", a.position)
    var sf = a.sprite_frames
    var count = 0
    for clip in sf.get_animation_names():
        if clip == "demonstratie":
            assert(sf.get_frame_count(clip) == 32)
            continue
        assert(sf.get_frame_count(clip) == 4)
        for i in 4:
            var region = sf.get_frame_texture(clip, i)
            assert(region.get_size() == Vector2(704,704))
            assert(region.atlas.get_size() == Vector2(1254,1254))
            count += 1
    print("ATLAS ",count)
    for folder in ["Joc","Tarot"]:
        var n = 0
        for f in DirAccess.get_files_at("res://"+folder):
            if f.ends_with(".png"):
                var tex = load("res://"+folder+"/"+f)
                assert(tex != null)
                n+=1
        print(folder," ",n)
    print("QA PASSED")
    quit()