import openfl.filters.ShaderFilter;

var filterTargets:Array<FlxCamera> = [];

function postCreate() {
    for (cam in FlxG.cameras.list)
        filterTargets.push(cam);
}

function isInactiveShader(shader):Bool {
    if (!(shader is CustomShader)) return false;

    // Only bypass exact identity settings. Keep every active effect unchanged.
    switch (shader.fileName) {
        case "blackwhite": return shader.grayness == 0;
        case "static": return shader.strength == 0;
        case "waterDistortion": return shader.strength == 0;
        case "impact_frames": return shader.threshold == -1;
        case "glitching2": return shader.glitchAmount == 0;
        case "bloom": return shader.brightness == 1 && shader.size == 0;
        case "bloom_new": return shader.brightness <= 0 || shader.size <= 0;
    }
    return false;
}

function draw(event) {
    for (cam in filterTargets) {
        // Camera.update has already cloned the filters for OpenFL this frame.
        // Compact that render list in place to avoid a second set of clones.
        var rendered = cam.flashSprite.__filters;
        if (rendered == null) continue;
        var count:Int = 0;

        for (filter in rendered) {
            if ((filter is ShaderFilter) && isInactiveShader(filter.shader)) continue;
            rendered[count++] = filter;
        }
        rendered.resize(count);

        // Leave camera.filters untouched: its complete list restores each
        // effect in the original position on the next camera update.
        if (count == 0) cam.flashSprite.filters = null;
    }
}
