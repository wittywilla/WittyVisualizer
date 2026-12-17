fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var p_10: vec2<f32>;
    var field: f32 = 0f;
    var pull: vec2<f32> = vec2(0f);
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
    loop {
        let _e35 = i_2;
        if !((_e35 < 7i)) {
            break;
        }
        {
            let _e42 = i_2;
            n_2 = f32(_e42);
            let _e45 = global.iTimes;
            let _e48 = n_2;
            let _e53 = n_2;
            let _e60 = n_2;
            let _e64 = global.iView;
            let _e67 = global.iTimes;
            let _e70 = n_2;
            let _e75 = n_2;
            at = vec2<f32>(((sin(((_e45.y * (0.17f + (_e48 * 0.031f))) + (_e53 * 2.1f))) * (0.35f + (0.09f * _e60))) * _e64.z), (sin(((_e67.y * (0.13f + (_e70 * 0.023f))) + (_e75 * 4.3f))) * 0.82f));
            let _e86 = n_2;
            let _e90 = i_2;
            if (_e90 < 3i) {
                let _e93 = global.iBands;
                local_1 = _e93.x;
            } else {
                let _e95 = i_2;
                if (_e95 < 5i) {
                    let _e98 = global.iBands;
                    local = _e98.y;
                } else {
                    let _e100 = global.iBands;
                    local = _e100.z;
                }
                let _e103 = local;
                local_1 = _e103;
            }
            let _e105 = local_1;
            let _e107 = global.iStyle;
            size = ((0.17f + (0.03f * _e86)) + ((0.1f * _e105) * _e107.x));
            let _e112 = p_10;
            let _e113 = at;
            d = (_e112 - _e113);
            let _e116 = size;
            let _e117 = size;
            let _e119 = d;
            let _e120 = d;
            w = ((_e116 * _e117) / (dot(_e119, _e120) + 0.002f));
            let _e126 = field;
            let _e127 = w;
            field = (_e126 + _e127);
            let _e129 = pull;
            let _e130 = d;
            let _e131 = w;
            let _e133 = w;
            pull = (_e129 - ((_e130 * _e131) * _e133));
        }
        continuing {
            let _e39 = i_2;
            i_2 = (_e39 + 1i);
        }
    }
    let _e137 = global.iTimes;
    let _e142 = palette((0.55f + (_e137.y * 0.01f)));
    let _e148 = p_10;
    back = (_e142 * (0.05f + (0.18f * smoothstep(1f, -1f, _e148.y))));
    let _e157 = field;
    body = smoothstep(0.95f, 1.1f, _e157);
    let _e160 = pull;
    let _e161 = pull;
    n_3 = (_e160 / vec2((length(_e161) + 0.001f)));
    let _e170 = n_3;
    let _e183 = field;
    light = (0.55f + ((0.45f * dot(_e170, vec2<f32>(0.09950372f, -0.99503714f))) * smoothstep(5f, 1.5f, _e183)));
    let _e188 = field;
    let _e193 = p_10;
    let _e198 = global.iTimes;
    let _e203 = palette((((min(_e188, 2.6f) * 0.14f) + (_e193.y * 0.12f)) + (_e198.y * 0.015f)));
    wax = _e203;
    let _e205 = back;
    let _e206 = wax;
    let _e209 = light;
    let _e213 = body;
    c_1 = mix(_e205, (_e206 * (0.4f + (0.75f * _e209))), vec3(_e213));
    let _e219 = field;
    let _e222 = body;
    rim = (smoothstep(0.75f, 0.97f, _e219) * (1f - _e222));
    let _e226 = c_1;
    let _e227 = wax;
    let _e228 = rim;
    c_1 = (_e226 + ((_e227 * _e228) * 0.75f));
    let _e235 = field;
    let _e246 = n_3;
    highlight = (pow(max(0f, (1f - (abs((_e235 - 1.5f)) * 1.3f))), 8f) * max(0f, dot(_e246, vec2<f32>(-0.3162278f, -0.9486833f))));
    let _e260 = c_1;
    let _e265 = highlight;
    c_1 = (_e260 + ((vec3<f32>(1f, 0.95f, 0.85f) * _e265) * 0.28f));
    let _e270 = c_1;
    return vec4<f32>(_e270.x, _e270.y, _e270.z, 1f);
}
