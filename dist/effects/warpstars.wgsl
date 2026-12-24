fn lately(x_14: f32) -> f32 {
    var x_15: f32;

    x_15 = x_14;
    let _e26 = x_15;
    let _e28 = history(_e26, 0.143f);
    let _e29 = x_15;
    let _e31 = history(_e29, 0.857f);
    let _e35 = x_15;
    let _e37 = history(_e35, 0.286f);
    let _e38 = x_15;
    let _e40 = history(_e38, 0.714f);
    let _e45 = x_15;
    let _e47 = history(_e45, 0.429f);
    let _e48 = x_15;
    let _e50 = history(_e48, 0.571f);
    return (((0.0538f * (_e28 + _e31)) + (0.1746f * (_e37 + _e40))) + (0.2716f * (_e47 + _e50)));
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var old: vec3<f32>;
    var p_10: vec2<f32>;
    var haze: f32;
    var c_1: vec3<f32>;
    var loud: f32;
    var stretch: f32;
    var turn: mat2x2<f32>;
    var i_2: i32 = 0i;
    var f_1: f32;
    var xy: vec2<f32>;
    var z: f32;
    var head: vec2<f32>;
    var tail: vec2<f32>;
    var w: f32;
    var r: f32;
    var near: f32;
    var g: f32;

    uv_5 = uv_4;
    let _e25 = uv_5;
    let _e26 = prev(_e25);
    let _e30 = global.iStyle;
    old = (_e26.xyz * (0.62f + (0.1f * _e30.y)));
    let _e36 = uv_5;
    let _e37 = centred(_e36);
    p_10 = _e37;
    let _e39 = global.iTimes;
    let _e43 = rot((_e39.y * 0.02f));
    let _e44 = p_10;
    let _e48 = global.iTimes;
    let _e54 = fbm((((_e43 * _e44) * 1.1f) + vec2((_e48.y * 0.015f))));
    haze = _e54;
    let _e56 = old;
    let _e58 = global.iTimes;
    let _e63 = palette((0.55f + (_e58.y * 0.012f)));
    let _e64 = haze;
    let _e70 = global.iStyle;
    c_1 = max(_e56, ((_e63 * pow(_e64, 3f)) * mix(0.3f, 0.36f, _e70.y)));
    let _e77 = lately(0.1f);
    let _e79 = lately(0.4f);
    let _e82 = lately(0.7f);
    loud = (((_e77 + _e79) + _e82) / 3f);
    let _e90 = lately(0.08f);
    let _e92 = global.iStyle;
    let _e97 = global.iStyle;
    stretch = ((0.012f + ((0.055f * _e90) * _e92.x)) + (0.02f * _e97.w));
    let _e102 = global.iTimes;
    let _e106 = rot((_e102.y * 0.04f));
    turn = _e106;
    loop {
        let _e110 = i_2;
        if !((_e110 < 160i)) {
            break;
        }
        {
            let _e117 = i_2;
            f_1 = (f32(_e117) * 6.875f);
            let _e122 = turn;
            let _e123 = f_1;
            let _e126 = hash((_e123 * 1.31f));
            let _e127 = f_1;
            let _e130 = hash((_e127 * 2.77f));
            xy = (_e122 * ((vec2<f32>(_e126, _e130) - vec2(0.5f)) * 2.4f));
            let _e139 = f_1;
            let _e142 = hash((_e139 * 0.73f));
            let _e143 = global.iTimes;
            z = max(fract((_e142 - (_e143.y * 0.14f))), 0.002f);
            let _e153 = xy;
            let _e155 = z;
            head = ((0.6f * _e153) / vec2(max(_e155, 0.02f)));
            let _e162 = xy;
            let _e164 = z;
            let _e165 = stretch;
            tail = ((0.6f * _e162) / vec2(max((_e164 + _e165), 0.02f)));
            let _e175 = z;
            let _e181 = global.iBands;
            w = ((0.004f + (0.009f * (1f - _e175))) * (1f + (0.5f * _e181.z)));
            let _e187 = p_10;
            let _e188 = tail;
            let _e189 = head;
            let _e190 = segment(_e187, _e188, _e189);
            let _e191 = w;
            r = (_e190 / _e191);
            let _e196 = z;
            near = smoothstep(1f, 0.72f, _e196);
            let _e201 = r;
            let _e202 = r;
            g = max(0f, (1f - (_e201 * _e202)));
            let _e207 = c_1;
            let _e210 = f_1;
            let _e213 = global.iTimes;
            let _e218 = palette(((_e210 * 0.013f) + (_e213.y * 0.02f)));
            let _e222 = near;
            let _e226 = loud;
            let _e230 = g;
            let _e232 = g;
            c_1 = (_e207 + ((((mix(vec3(1f), _e218, vec3(0.8f)) * _e222) * (0.7f + (0.95f * _e226))) * _e230) * _e232));
        }
        continuing {
            let _e114 = i_2;
            i_2 = (_e114 + 1i);
        }
    }
    let _e235 = c_1;
    let _e237 = c_1;
    let _e239 = c_1;
    let _e242 = c_1;
    let _e247 = (_e235 / vec3(max(1f, max(max(_e237.x, _e239.y), _e242.z))));
    return vec4<f32>(_e247.x, _e247.y, _e247.z, 1f);
}
