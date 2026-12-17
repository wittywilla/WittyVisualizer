fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var old: vec3<f32>;
    var p_10: vec2<f32>;
    var haze: f32;
    var c_1: vec3<f32>;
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
    let _e23 = uv_5;
    let _e24 = prev(_e23);
    let _e28 = global.iStyle;
    old = (_e24.xyz * (0.62f + (0.1f * _e28.y)));
    let _e34 = uv_5;
    let _e35 = centred(_e34);
    p_10 = _e35;
    let _e37 = global.iTimes;
    let _e41 = rot((_e37.y * 0.02f));
    let _e42 = p_10;
    let _e46 = global.iTimes;
    let _e52 = fbm((((_e41 * _e42) * 1.1f) + vec2((_e46.y * 0.015f))));
    haze = _e52;
    let _e54 = old;
    let _e56 = global.iTimes;
    let _e61 = palette((0.55f + (_e56.y * 0.012f)));
    let _e62 = haze;
    c_1 = max(_e54, ((_e61 * pow(_e62, 3f)) * 0.17f));
    let _e72 = global.iBands;
    let _e75 = global.iStyle;
    let _e80 = global.iStyle;
    stretch = ((0.012f + ((0.05f * _e72.x) * _e75.x)) + (0.03f * _e80.w));
    let _e85 = global.iTimes;
    let _e89 = rot((_e85.y * 0.04f));
    turn = _e89;
    loop {
        let _e93 = i_2;
        if !((_e93 < 160i)) {
            break;
        }
        {
            let _e100 = i_2;
            f_1 = (f32(_e100) * 6.875f);
            let _e105 = turn;
            let _e106 = f_1;
            let _e109 = hash((_e106 * 1.31f));
            let _e110 = f_1;
            let _e113 = hash((_e110 * 2.77f));
            xy = (_e105 * ((vec2<f32>(_e109, _e113) - vec2(0.5f)) * 2.4f));
            let _e122 = f_1;
            let _e125 = hash((_e122 * 0.73f));
            let _e126 = global.iTimes;
            z = max(fract((_e125 - (_e126.y * 0.14f))), 0.002f);
            let _e136 = xy;
            let _e138 = z;
            head = ((0.6f * _e136) / vec2(max(_e138, 0.02f)));
            let _e145 = xy;
            let _e147 = z;
            let _e148 = stretch;
            tail = ((0.6f * _e145) / vec2(max((_e147 + _e148), 0.02f)));
            let _e158 = z;
            let _e164 = global.iBands;
            w = ((0.004f + (0.009f * (1f - _e158))) * (1f + (0.5f * _e164.z)));
            let _e170 = p_10;
            let _e171 = tail;
            let _e172 = head;
            let _e173 = segment(_e170, _e171, _e172);
            let _e174 = w;
            r = (_e173 / _e174);
            let _e179 = z;
            near = smoothstep(1f, 0.72f, _e179);
            let _e184 = r;
            let _e185 = r;
            g = max(0f, (1f - (_e184 * _e185)));
            let _e190 = c_1;
            let _e193 = f_1;
            let _e196 = global.iTimes;
            let _e201 = palette(((_e193 * 0.013f) + (_e196.y * 0.02f)));
            let _e205 = near;
            let _e209 = global.iBands;
            let _e214 = g;
            let _e216 = g;
            c_1 = (_e190 + ((((mix(vec3(1f), _e201, vec3(0.8f)) * _e205) * (0.6f + (0.8f * _e209.w))) * _e214) * _e216));
        }
        continuing {
            let _e97 = i_2;
            i_2 = (_e97 + 1i);
        }
    }
    let _e219 = c_1;
    return vec4<f32>(_e219.x, _e219.y, _e219.z, 1f);
}
