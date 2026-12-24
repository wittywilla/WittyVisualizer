fn evenly(c_1: vec3<f32>, light: f32, k: f32) -> vec3<f32> {
    var c_2: vec3<f32>;
    var light_1: f32;
    var k_1: f32;

    c_2 = c_1;
    light_1 = light;
    k_1 = k;
    let _e29 = c_2;
    let _e30 = light_1;
    let _e31 = c_2;
    let _e32 = c_2;
    let _e43 = k_1;
    c_2 = (_e29 * pow((_e30 / max(dot((_e31 * _e32), vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.02f)), (0.5f * _e43)));
    let _e47 = c_2;
    let _e49 = c_2;
    let _e51 = c_2;
    let _e54 = c_2;
    return (_e47 / vec3(max(1f, max(max(_e49.x, _e51.y), _e54.z))));
}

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

fn surface(p_10: vec2<f32>) -> f32 {
    var p_11: vec2<f32>;
    var h: f32 = 0f;
    var i_2: i32 = 0i;
    var age_2: f32;
    var id: f32;
    var at: vec2<f32>;
    var d: f32;
    var front: f32;

    p_11 = p_10;
    loop {
        let _e29 = i_2;
        if !((_e29 < 4i)) {
            break;
        }
        {
            let _e36 = i_2;
            let _e38 = global.iBeats[_e36];
            age_2 = _e38;
            let _e40 = age_2;
            if (_e40 > 6f) {
                continue;
            }
            let _e43 = global.iTimes;
            let _e45 = i_2;
            id = (_e43.w - f32(_e45));
            let _e49 = id;
            let _e52 = global.iStyle;
            let _e55 = hash(((_e49 * 3.71f) + _e52.z));
            let _e56 = id;
            let _e59 = global.iStyle;
            let _e62 = hash(((_e56 * 9.13f) + _e59.z));
            let _e68 = global.iView;
            at = ((vec2<f32>(_e55, _e62) - vec2(0.5f)) * vec2<f32>((1.6f * _e68.z), 1.6f));
            let _e75 = p_11;
            let _e76 = at;
            d = length((_e75 - _e76));
            let _e80 = age_2;
            front = (_e80 * 0.55f);
            let _e84 = h;
            let _e85 = d;
            let _e86 = front;
            let _e91 = d;
            let _e92 = front;
            let _e100 = age_2;
            let _e108 = age_2;
            h = (_e84 + (((sin(((_e85 - _e86) * 13f)) * exp((-(abs((_e91 - _e92))) * 2.6f))) * exp((-(_e100) * 0.55f))) * smoothstep(0f, 0.5f, _e108)));
        }
        continuing {
            let _e33 = i_2;
            i_2 = (_e33 + 1i);
        }
    }
    let _e112 = h;
    let _e114 = p_11;
    let _e118 = global.iTimes;
    let _e125 = p_11;
    let _e129 = global.iTimes;
    return (_e112 + ((0.12f * sin(((_e114.x * 3.1f) + (_e118.y * 0.25f)))) * sin(((_e125.y * 2.7f) - (_e129.y * 0.2f)))));
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var p_12: vec2<f32>;
    var e: f32 = 0.012f;
    var h_1: f32;
    var hx: f32;
    var hy: f32;
    var hx2_: f32;
    var hy2_: f32;
    var slope: vec2<f32>;
    var gather: f32;
    var bent: vec2<f32>;
    var deep: vec3<f32>;
    var cell: vec2<f32>;
    var tile: f32;
    var c_3: vec3<f32>;
    var caustic: f32;
    var glint: f32;

    uv_5 = uv_4;
    let _e25 = uv_5;
    let _e26 = centred(_e25);
    p_12 = _e26;
    let _e30 = p_12;
    let _e31 = surface(_e30);
    h_1 = _e31;
    let _e33 = p_12;
    let _e34 = e;
    let _e38 = surface((_e33 + vec2<f32>(_e34, 0f)));
    hx = _e38;
    let _e40 = p_12;
    let _e42 = e;
    let _e45 = surface((_e40 + vec2<f32>(0f, _e42)));
    hy = _e45;
    let _e47 = p_12;
    let _e48 = e;
    let _e52 = surface((_e47 - vec2<f32>(_e48, 0f)));
    hx2_ = _e52;
    let _e54 = p_12;
    let _e56 = e;
    let _e59 = surface((_e54 - vec2<f32>(0f, _e56)));
    hy2_ = _e59;
    let _e61 = hx;
    let _e62 = hx2_;
    let _e64 = hy;
    let _e65 = hy2_;
    let _e69 = e;
    slope = (vec2<f32>((_e61 - _e62), (_e64 - _e65)) / vec2((2f * _e69)));
    let _e74 = hx;
    let _e75 = hx2_;
    let _e77 = hy;
    let _e79 = hy2_;
    let _e82 = h_1;
    let _e85 = e;
    let _e86 = e;
    gather = ((((((_e74 + _e75) + _e77) + _e79) - (4f * _e82)) / (_e85 * _e86)) * 0.012f);
    let _e92 = p_12;
    let _e93 = slope;
    bent = (_e92 + (_e93 * 0.035f));
    let _e99 = global.iTimes;
    let _e104 = palette((0.55f + (_e99.y * 0.012f)));
    deep = ((_e104 * 0.3f) + vec3<f32>(0f, 0.05f, 0.09f));
    let _e113 = bent;
    cell = abs((fract(((_e113 * 3f) + vec2(0.5f))) - vec2(0.5f)));
    let _e127 = cell;
    let _e129 = cell;
    tile = smoothstep(0.47f, 0.5f, max(_e127.x, _e129.y));
    let _e134 = deep;
    let _e137 = tile;
    c_3 = (_e134 * (1f - (0.3f * _e137)));
    let _e142 = bent;
    let _e145 = global.iTimes;
    let _e149 = global.iTimes;
    let _e155 = fbm(((_e142 * 2.4f) + vec2<f32>((_e145.y * 0.1f), (_e149.y * 0.07f))));
    caustic = _e155;
    let _e157 = c_3;
    let _e159 = global.iTimes;
    let _e164 = palette((0.5f + (_e159.y * 0.012f)));
    let _e165 = caustic;
    c_3 = (_e157 + ((_e164 * pow(_e165, 2.5f)) * 0.55f));
    let _e172 = c_3;
    let _e174 = gather;
    let _e177 = global.iStyle;
    let _e185 = global.iStyle;
    let _e192 = global.iStyle;
    c_3 = (_e172 * ((1f + clamp((_e174 * mix(0.33f, 0.46f, _e177.y)), -0.25f, mix(0.24f, 0.28f, _e185.y))) * mix(1.19f, 1.27f, _e192.y)));
    let _e197 = c_3;
    let _e198 = c_3;
    let _e201 = evenly(_e198, 0.17f, 0.18f);
    let _e202 = global.iStyle;
    c_3 = mix(_e197, _e201, vec3(_e202.y));
    let _e207 = slope;
    let _e210 = (-(_e207) * 0.16f);
    glint = pow(max(0f, dot(normalize(vec3<f32>(_e210.x, _e210.y, 1f)), vec3<f32>(0.30028543f, 0.45042813f, 0.84079915f))), 40f);
    let _e230 = c_3;
    let _e235 = glint;
    let _e239 = global.iStyle;
    let _e246 = lately(0.3f);
    let _e248 = global.iStyle;
    c_3 = (_e230 + (((vec3<f32>(1f, 0.98f, 0.92f) * _e235) * mix(1f, 0.4f, _e239.y)) * (0.25f + ((0.5f * _e246) * _e248.x))));
    let _e254 = c_3;
    return vec4<f32>(_e254.x, _e254.y, _e254.z, 1f);
}
