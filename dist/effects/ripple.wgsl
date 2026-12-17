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
        let _e27 = i_2;
        if !((_e27 < 4i)) {
            break;
        }
        {
            let _e34 = i_2;
            let _e36 = global.iParams[_e34];
            age_2 = _e36;
            let _e38 = age_2;
            if (_e38 > 6f) {
                continue;
            }
            let _e41 = global.iTimes;
            let _e43 = i_2;
            id = (_e41.w - f32(_e43));
            let _e47 = id;
            let _e50 = global.iStyle;
            let _e53 = hash(((_e47 * 3.71f) + _e50.z));
            let _e54 = id;
            let _e57 = global.iStyle;
            let _e60 = hash(((_e54 * 9.13f) + _e57.z));
            let _e66 = global.iView;
            at = ((vec2<f32>(_e53, _e60) - vec2(0.5f)) * vec2<f32>((1.6f * _e66.z), 1.6f));
            let _e73 = p_11;
            let _e74 = at;
            d = length((_e73 - _e74));
            let _e78 = age_2;
            front = (_e78 * 0.55f);
            let _e82 = h;
            let _e83 = d;
            let _e84 = front;
            let _e89 = d;
            let _e90 = front;
            let _e98 = age_2;
            h = (_e82 + ((sin(((_e83 - _e84) * 13f)) * exp((-(abs((_e89 - _e90))) * 2.6f))) * exp((-(_e98) * 0.55f))));
        }
        continuing {
            let _e31 = i_2;
            i_2 = (_e31 + 1i);
        }
    }
    let _e105 = h;
    let _e107 = p_11;
    let _e111 = global.iTimes;
    let _e118 = p_11;
    let _e122 = global.iTimes;
    return (_e105 + ((0.12f * sin(((_e107.x * 3.1f) + (_e111.y * 0.25f)))) * sin(((_e118.y * 2.7f) - (_e122.y * 0.2f)))));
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
    var c_1: vec3<f32>;
    var caustic: f32;
    var glint: f32;

    uv_5 = uv_4;
    let _e23 = uv_5;
    let _e24 = centred(_e23);
    p_12 = _e24;
    let _e28 = p_12;
    let _e29 = surface(_e28);
    h_1 = _e29;
    let _e31 = p_12;
    let _e32 = e;
    let _e36 = surface((_e31 + vec2<f32>(_e32, 0f)));
    hx = _e36;
    let _e38 = p_12;
    let _e40 = e;
    let _e43 = surface((_e38 + vec2<f32>(0f, _e40)));
    hy = _e43;
    let _e45 = p_12;
    let _e46 = e;
    let _e50 = surface((_e45 - vec2<f32>(_e46, 0f)));
    hx2_ = _e50;
    let _e52 = p_12;
    let _e54 = e;
    let _e57 = surface((_e52 - vec2<f32>(0f, _e54)));
    hy2_ = _e57;
    let _e59 = hx;
    let _e60 = hx2_;
    let _e62 = hy;
    let _e63 = hy2_;
    let _e67 = e;
    slope = (vec2<f32>((_e59 - _e60), (_e62 - _e63)) / vec2((2f * _e67)));
    let _e72 = hx;
    let _e73 = hx2_;
    let _e75 = hy;
    let _e77 = hy2_;
    let _e80 = h_1;
    let _e83 = e;
    let _e84 = e;
    gather = ((((((_e72 + _e73) + _e75) + _e77) - (4f * _e80)) / (_e83 * _e84)) * 0.012f);
    let _e90 = p_12;
    let _e91 = slope;
    bent = (_e90 + (_e91 * 0.035f));
    let _e97 = global.iTimes;
    let _e102 = palette((0.55f + (_e97.y * 0.012f)));
    deep = ((_e102 * 0.3f) + vec3<f32>(0f, 0.05f, 0.09f));
    let _e111 = bent;
    cell = abs((fract(((_e111 * 3f) + vec2(0.5f))) - vec2(0.5f)));
    let _e125 = cell;
    let _e127 = cell;
    tile = smoothstep(0.47f, 0.5f, max(_e125.x, _e127.y));
    let _e132 = deep;
    let _e135 = tile;
    c_1 = (_e132 * (1f - (0.3f * _e135)));
    let _e140 = bent;
    let _e143 = global.iTimes;
    let _e147 = global.iTimes;
    let _e153 = fbm(((_e140 * 2.4f) + vec2<f32>((_e143.y * 0.1f), (_e147.y * 0.07f))));
    caustic = _e153;
    let _e155 = c_1;
    let _e157 = global.iTimes;
    let _e162 = palette((0.5f + (_e157.y * 0.012f)));
    let _e163 = caustic;
    c_1 = (_e155 + ((_e162 * pow(_e163, 2.5f)) * 0.55f));
    let _e170 = c_1;
    let _e172 = gather;
    c_1 = (_e170 * (1f + clamp(_e172, -0.6f, 1.6f)));
    let _e180 = slope;
    let _e183 = (-(_e180) * 0.16f);
    glint = pow(max(0f, dot(normalize(vec3<f32>(_e183.x, _e183.y, 1f)), vec3<f32>(0.30028543f, 0.45042813f, 0.84079915f))), 40f);
    let _e203 = c_1;
    let _e208 = glint;
    let _e212 = global.iBands;
    let _e215 = global.iStyle;
    c_1 = (_e203 + ((vec3<f32>(1f, 0.98f, 0.92f) * _e208) * (0.25f + ((0.55f * _e212.w) * _e215.x))));
    let _e221 = c_1;
    return vec4<f32>(_e221.x, _e221.y, _e221.z, 1f);
}
