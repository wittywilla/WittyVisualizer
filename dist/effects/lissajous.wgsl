fn knot(x_14: f32) -> vec2<f32> {
    var x_15: f32;
    var s_1: vec2<f32>;

    x_15 = x_14;
    let _e23 = x_15;
    let _e24 = waveL(_e23);
    let _e25 = x_15;
    let _e29 = waveR(fract((_e25 + 0.07f)));
    s_1 = vec2<f32>(_e24, _e29);
    let _e32 = global.iTimes;
    let _e36 = rot((_e32.y * 0.07f));
    let _e37 = s_1;
    let _e40 = global.iStyle;
    return (_e36 * (_e37 * (1.4f + (0.8f * _e40.x))));
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var q: vec2<f32>;
    var old: vec3<f32>;
    var c_1: vec3<f32>;
    var p_10: vec2<f32>;
    var a_5: vec2<f32>;
    var i_2: i32 = 0i;
    var f_1: f32;
    var b_2: vec2<f32>;
    var len: f32;
    var w: f32;
    var r: f32;
    var bright: f32;
    var g: f32;

    uv_5 = uv_4;
    let _e23 = uv_5;
    let _e29 = global.iBands;
    let _e32 = global.iStyle;
    q = (((_e23 - vec2(0.5f)) * (0.992f - ((0.01f * _e29.x) * _e32.x))) + vec2(0.5f));
    let _e41 = q;
    let _e42 = prev(_e41);
    let _e46 = global.iStyle;
    old = (_e42.xyz * (0.88f - (0.03f * _e46.y)));
    let _e52 = old;
    c_1 = (_e52 + vec3<f32>(0.002f, 0.002f, 0.004f));
    let _e59 = uv_5;
    let _e60 = centred(_e59);
    p_10 = _e60;
    let _e63 = knot(0f);
    a_5 = _e63;
    loop {
        let _e67 = i_2;
        if !((_e67 < 96i)) {
            break;
        }
        {
            let _e74 = i_2;
            f_1 = (f32((_e74 + 1i)) / 96f);
            let _e81 = f_1;
            let _e82 = knot(_e81);
            b_2 = _e82;
            let _e84 = b_2;
            let _e85 = a_5;
            len = length((_e84 - _e85));
            w = 0.014f;
            let _e91 = p_10;
            let _e92 = a_5;
            let _e93 = b_2;
            let _e94 = segment(_e91, _e92, _e93);
            let _e95 = w;
            r = (_e94 / _e95);
            let _e100 = len;
            bright = ((0.5f / (1f + (_e100 * 6f))) + 0.06f);
            let _e110 = r;
            let _e111 = r;
            g = max(0f, (1f - (_e110 * _e111)));
            let _e116 = c_1;
            let _e117 = f_1;
            let _e120 = global.iTimes;
            let _e125 = palette(((_e117 * 0.8f) + (_e120.y * 0.04f)));
            let _e126 = bright;
            let _e128 = g;
            let _e130 = g;
            c_1 = (_e116 + (((_e125 * _e126) * _e128) * _e130));
            let _e133 = b_2;
            a_5 = _e133;
        }
        continuing {
            let _e71 = i_2;
            i_2 = (_e71 + 1i);
        }
    }
    let _e134 = c_1;
    return vec4<f32>(_e134.x, _e134.y, _e134.z, 1f);
}
