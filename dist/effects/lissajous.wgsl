fn soft(c_1: vec3<f32>, most: f32) -> vec3<f32> {
    var c_2: vec3<f32>;
    var most_1: f32;
    var top: f32;

    c_2 = c_1;
    most_1 = most;
    let _e27 = c_2;
    let _e29 = c_2;
    let _e32 = c_2;
    top = max(max(_e27.x, _e29.y), max(_e32.z, 0.0001f));
    let _e38 = c_2;
    let _e39 = most_1;
    let _e41 = top;
    let _e43 = most_1;
    let _e48 = top;
    return (_e38 * ((_e39 * (1f - exp((-(_e41) / _e43)))) / _e48));
}

fn rose(c_3: vec3<f32>) -> vec3<f32> {
    var c_4: vec3<f32>;
    var lack: f32;

    c_4 = c_3;
    let _e27 = c_4;
    let _e30 = c_4;
    let _e33 = c_4;
    let _e35 = c_4;
    let _e39 = c_4;
    let _e41 = c_4;
    lack = max(0f, ((((0.38f * _e27.x) * _e30.x) - (_e33.y * _e35.y)) - (_e39.z * _e41.z)));
    let _e47 = c_4;
    let _e49 = c_4;
    let _e54 = c_4;
    let _e61 = lack;
    let _e65 = sqrt(((max(_e49.yz, vec2(0f)) * max(_e54.yz, vec2(0f))) + vec2((0.5f * _e61))));
    return vec3<f32>(_e47.x, _e65.x, _e65.y);
}

fn knot(x_14: f32) -> vec2<f32> {
    var x_15: f32;
    var s_1: vec2<f32>;

    x_15 = x_14;
    let _e25 = x_15;
    let _e26 = waveL(_e25);
    let _e27 = x_15;
    let _e31 = waveR(fract((_e27 + 0.07f)));
    s_1 = vec2<f32>(_e26, _e31);
    let _e34 = global.iTimes;
    let _e38 = rot((_e34.y * 0.07f));
    let _e39 = s_1;
    let _e42 = global.iStyle;
    return (_e38 * (_e39 * (1.4f + (0.8f * _e42.x))));
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var q: vec2<f32>;
    var hold: f32;
    var old: vec3<f32>;
    var light: vec3<f32> = vec3(0f);
    var sum: f32 = 0f;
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
    var s_2: f32;

    uv_5 = uv_4;
    let _e25 = uv_5;
    let _e31 = global.iBands;
    let _e34 = global.iStyle;
    q = (((_e25 - vec2(0.5f)) * (0.992f - ((0.01f * _e31.x) * _e34.x))) + vec2(0.5f));
    let _e45 = global.iStyle;
    hold = (0.955f + (0.01f * _e45.y));
    let _e50 = q;
    let _e51 = prev(_e50);
    let _e53 = hold;
    old = (_e51.xyz * _e53);
    let _e61 = uv_5;
    let _e62 = centred(_e61);
    p_10 = _e62;
    let _e65 = knot(0f);
    a_5 = _e65;
    loop {
        let _e69 = i_2;
        if !((_e69 < 96i)) {
            break;
        }
        {
            let _e76 = i_2;
            f_1 = (f32((_e76 + 1i)) / 96f);
            let _e83 = f_1;
            let _e84 = knot(_e83);
            b_2 = _e84;
            let _e86 = b_2;
            let _e87 = a_5;
            len = length((_e86 - _e87));
            w = 0.02f;
            let _e93 = p_10;
            let _e94 = a_5;
            let _e95 = b_2;
            let _e96 = segment(_e93, _e94, _e95);
            let _e97 = w;
            r = (_e96 / _e97);
            let _e102 = len;
            bright = ((1.3f / (1f + (_e102 * 6f))) + 0.12f);
            let _e112 = r;
            let _e113 = r;
            g = max(0f, (1f - (_e112 * _e113)));
            let _e118 = bright;
            let _e119 = g;
            let _e121 = g;
            s_2 = ((_e118 * _e119) * _e121);
            let _e124 = sum;
            let _e125 = s_2;
            let _e126 = s_2;
            sum = (_e124 + (_e125 * _e126));
            let _e129 = light;
            let _e130 = f_1;
            let _e133 = global.iTimes;
            let _e138 = palette(((_e130 * 0.8f) + (_e133.y * 0.04f)));
            let _e139 = rose(_e138);
            let _e140 = s_2;
            let _e142 = s_2;
            light = (_e129 + ((_e139 * _e140) * _e142));
            let _e145 = b_2;
            a_5 = _e145;
        }
        continuing {
            let _e73 = i_2;
            i_2 = (_e73 + 1i);
        }
    }
    let _e146 = old;
    let _e147 = old;
    let _e148 = light;
    let _e149 = sum;
    let _e158 = soft(((_e148 / vec3(sqrt(max(_e149, 0.0001f)))) * 3.2f), 1f);
    let _e161 = global.iStyle;
    light = max(_e146, mix(_e147, _e158, vec3(mix(0.7f, 0.55f, _e161.y))));
    let _e167 = light;
    let _e173 = hold;
    let _e176 = (_e167 + (vec3<f32>(0.02f, 0.02f, 0.04f) * (1f - _e173)));
    return vec4<f32>(_e176.x, _e176.y, _e176.z, 1f);
}
