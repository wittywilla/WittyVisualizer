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
    var p_10: vec2<f32>;
    var field: f32 = 0f;
    var pull: vec2<f32> = vec2(0f);
    var low: f32;
    var middle: f32;
    var top: f32;
    var i_2: i32 = 0i;
    var n_2: f32;
    var at: vec2<f32>;
    var local: f32;
    var local_1: f32;
    var size: f32;
    var d: vec2<f32>;
    var w: f32;
    var back: vec3<f32>;
    var body: f32;
    var n_3: vec2<f32>;
    var light: f32;
    var wax: vec3<f32>;
    var c_1: vec3<f32>;
    var rim: f32;
    var highlight: f32;

    uv_5 = uv_4;
    let _e25 = uv_5;
    let _e26 = centred(_e25);
    p_10 = _e26;
    let _e34 = lately(0.08f);
    low = _e34;
    let _e37 = lately(0.4f);
    middle = _e37;
    let _e40 = lately(0.7f);
    top = _e40;
    loop {
        let _e44 = i_2;
        if !((_e44 < 7i)) {
            break;
        }
        {
            let _e51 = i_2;
            n_2 = f32(_e51);
            let _e54 = global.iTimes;
            let _e57 = n_2;
            let _e62 = n_2;
            let _e69 = n_2;
            let _e73 = global.iView;
            let _e76 = global.iTimes;
            let _e79 = n_2;
            let _e84 = n_2;
            at = vec2<f32>(((sin(((_e54.y * (0.17f + (_e57 * 0.031f))) + (_e62 * 2.1f))) * (0.35f + (0.09f * _e69))) * _e73.z), (sin(((_e76.y * (0.13f + (_e79 * 0.023f))) + (_e84 * 4.3f))) * 0.82f));
            let _e95 = n_2;
            let _e99 = i_2;
            if (_e99 < 3i) {
                let _e102 = low;
                local_1 = _e102;
            } else {
                let _e103 = i_2;
                if (_e103 < 5i) {
                    let _e106 = middle;
                    local = _e106;
                } else {
                    let _e107 = top;
                    local = _e107;
                }
                let _e109 = local;
                local_1 = _e109;
            }
            let _e111 = local_1;
            let _e113 = global.iStyle;
            size = ((0.17f + (0.03f * _e95)) + ((0.1f * _e111) * _e113.x));
            let _e118 = p_10;
            let _e119 = at;
            d = (_e118 - _e119);
            let _e122 = size;
            let _e123 = size;
            let _e125 = d;
            let _e126 = d;
            w = ((_e122 * _e123) / (dot(_e125, _e126) + 0.002f));
            let _e132 = field;
            let _e133 = w;
            field = (_e132 + _e133);
            let _e135 = pull;
            let _e136 = d;
            let _e137 = w;
            let _e139 = w;
            pull = (_e135 - ((_e136 * _e137) * _e139));
        }
        continuing {
            let _e48 = i_2;
            i_2 = (_e48 + 1i);
        }
    }
    let _e143 = global.iTimes;
    let _e148 = palette((0.55f + (_e143.y * 0.01f)));
    let _e154 = p_10;
    back = (_e148 * (0.05f + (0.18f * smoothstep(1f, -1f, _e154.y))));
    let _e163 = field;
    body = smoothstep(0.95f, 1.1f, _e163);
    let _e166 = pull;
    let _e167 = pull;
    n_3 = (_e166 / vec2((length(_e167) + 0.001f)));
    let _e176 = n_3;
    let _e189 = field;
    light = (0.55f + ((0.45f * dot(_e176, vec2<f32>(0.09950372f, -0.99503714f))) * smoothstep(5f, 1.5f, _e189)));
    let _e194 = field;
    let _e199 = p_10;
    let _e204 = global.iTimes;
    let _e209 = palette((((min(_e194, 2.6f) * 0.14f) + (_e199.y * 0.12f)) + (_e204.y * 0.015f)));
    wax = _e209;
    let _e211 = back;
    let _e212 = wax;
    let _e215 = light;
    let _e222 = body;
    c_1 = mix(_e211, min((_e212 * (0.53f + (0.76f * _e215))), vec3(1f)), vec3(_e222));
    let _e228 = field;
    let _e231 = body;
    rim = (smoothstep(0.75f, 0.97f, _e228) * (1f - _e231));
    let _e235 = c_1;
    let _e236 = wax;
    let _e237 = rim;
    c_1 = (_e235 + ((_e236 * _e237) * 0.75f));
    let _e244 = field;
    let _e255 = n_3;
    highlight = (pow(max(0f, (1f - (abs((_e244 - 1.5f)) * 1.3f))), 8f) * max(0f, dot(_e255, vec2<f32>(-0.3162278f, -0.9486833f))));
    let _e269 = c_1;
    let _e271 = c_1;
    let _e279 = highlight;
    c_1 = (_e269 + ((((vec3(1f) - _e271) * vec3<f32>(1f, 0.95f, 0.85f)) * _e279) * 0.3f));
    let _e284 = c_1;
    return vec4<f32>(_e284.x, _e284.y, _e284.z, 1f);
}
