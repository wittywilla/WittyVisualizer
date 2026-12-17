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
    c_1 = max(_e56, ((_e63 * pow(_e64, 3f)) * 0.17f));
    let _e74 = global.iBands;
    let _e77 = global.iStyle;
    let _e82 = global.iStyle;
    stretch = ((0.012f + ((0.05f * _e74.x) * _e77.x)) + (0.03f * _e82.w));
    let _e87 = global.iTimes;
    let _e91 = rot((_e87.y * 0.04f));
    turn = _e91;
    loop {
        let _e95 = i_2;
        if !((_e95 < 160i)) {
            break;
        }
        {
            let _e102 = i_2;
            f_1 = (f32(_e102) * 6.875f);
            let _e107 = turn;
            let _e108 = f_1;
            let _e111 = hash((_e108 * 1.31f));
            let _e112 = f_1;
            let _e115 = hash((_e112 * 2.77f));
            xy = (_e107 * ((vec2<f32>(_e111, _e115) - vec2(0.5f)) * 2.4f));
            let _e124 = f_1;
            let _e127 = hash((_e124 * 0.73f));
            let _e128 = global.iTimes;
            z = max(fract((_e127 - (_e128.y * 0.14f))), 0.002f);
            let _e138 = xy;
            let _e140 = z;
            head = ((0.6f * _e138) / vec2(max(_e140, 0.02f)));
            let _e147 = xy;
            let _e149 = z;
            let _e150 = stretch;
            tail = ((0.6f * _e147) / vec2(max((_e149 + _e150), 0.02f)));
            let _e160 = z;
            let _e166 = global.iBands;
            w = ((0.004f + (0.009f * (1f - _e160))) * (1f + (0.5f * _e166.z)));
            let _e172 = p_10;
            let _e173 = tail;
            let _e174 = head;
            let _e175 = segment(_e172, _e173, _e174);
            let _e176 = w;
            r = (_e175 / _e176);
            let _e181 = z;
            near = smoothstep(1f, 0.72f, _e181);
            let _e186 = r;
            let _e187 = r;
            g = max(0f, (1f - (_e186 * _e187)));
            let _e192 = c_1;
            let _e195 = f_1;
            let _e198 = global.iTimes;
            let _e203 = palette(((_e195 * 0.013f) + (_e198.y * 0.02f)));
            let _e207 = near;
            let _e211 = global.iBands;
            let _e216 = g;
            let _e218 = g;
            c_1 = (_e192 + ((((mix(vec3(1f), _e203, vec3(0.8f)) * _e207) * (0.6f + (0.8f * _e211.w))) * _e216) * _e218));
        }
        continuing {
            let _e99 = i_2;
            i_2 = (_e99 + 1i);
        }
    }
    let _e221 = c_1;
    return vec4<f32>(_e221.x, _e221.y, _e221.z, 1f);
}
