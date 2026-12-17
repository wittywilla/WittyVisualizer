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
    let _e23 = uv_5;
    let _e24 = centred(_e23);
    p_10 = _e24;
    loop {
        let _e33 = i_2;
        if !((_e33 < 7i)) {
            break;
        }
        {
            let _e40 = i_2;
            n_2 = f32(_e40);
            let _e43 = global.iTimes;
            let _e46 = n_2;
            let _e51 = n_2;
            let _e58 = n_2;
            let _e62 = global.iView;
            let _e65 = global.iTimes;
            let _e68 = n_2;
            let _e73 = n_2;
            at = vec2<f32>(((sin(((_e43.y * (0.17f + (_e46 * 0.031f))) + (_e51 * 2.1f))) * (0.35f + (0.09f * _e58))) * _e62.z), (sin(((_e65.y * (0.13f + (_e68 * 0.023f))) + (_e73 * 4.3f))) * 0.82f));
            let _e84 = n_2;
            let _e88 = i_2;
            if (_e88 < 3i) {
                let _e91 = global.iBands;
                local_1 = _e91.x;
            } else {
                let _e93 = i_2;
                if (_e93 < 5i) {
                    let _e96 = global.iBands;
                    local = _e96.y;
                } else {
                    let _e98 = global.iBands;
                    local = _e98.z;
                }
                let _e101 = local;
                local_1 = _e101;
            }
            let _e103 = local_1;
            let _e105 = global.iStyle;
            size = ((0.17f + (0.03f * _e84)) + ((0.1f * _e103) * _e105.x));
            let _e110 = p_10;
            let _e111 = at;
            d = (_e110 - _e111);
            let _e114 = size;
            let _e115 = size;
            let _e117 = d;
            let _e118 = d;
            w = ((_e114 * _e115) / (dot(_e117, _e118) + 0.002f));
            let _e124 = field;
            let _e125 = w;
            field = (_e124 + _e125);
            let _e127 = pull;
            let _e128 = d;
            let _e129 = w;
            let _e131 = w;
            pull = (_e127 - ((_e128 * _e129) * _e131));
        }
        continuing {
            let _e37 = i_2;
            i_2 = (_e37 + 1i);
        }
    }
    let _e135 = global.iTimes;
    let _e140 = palette((0.55f + (_e135.y * 0.01f)));
    let _e146 = p_10;
    back = (_e140 * (0.05f + (0.18f * smoothstep(1f, -1f, _e146.y))));
    let _e155 = field;
    body = smoothstep(0.95f, 1.1f, _e155);
    let _e158 = pull;
    let _e159 = pull;
    n_3 = (_e158 / vec2((length(_e159) + 0.001f)));
    let _e168 = n_3;
    let _e181 = field;
    light = (0.55f + ((0.45f * dot(_e168, vec2<f32>(0.09950372f, -0.99503714f))) * smoothstep(5f, 1.5f, _e181)));
    let _e186 = field;
    let _e191 = p_10;
    let _e196 = global.iTimes;
    let _e201 = palette((((min(_e186, 2.6f) * 0.14f) + (_e191.y * 0.12f)) + (_e196.y * 0.015f)));
    wax = _e201;
    let _e203 = back;
    let _e204 = wax;
    let _e207 = light;
    let _e211 = body;
    c_1 = mix(_e203, (_e204 * (0.4f + (0.75f * _e207))), vec3(_e211));
    let _e217 = field;
    let _e220 = body;
    rim = (smoothstep(0.75f, 0.97f, _e217) * (1f - _e220));
    let _e224 = c_1;
    let _e225 = wax;
    let _e226 = rim;
    c_1 = (_e224 + ((_e225 * _e226) * 0.75f));
    let _e233 = field;
    let _e244 = n_3;
    highlight = (pow(max(0f, (1f - (abs((_e233 - 1.5f)) * 1.3f))), 8f) * max(0f, dot(_e244, vec2<f32>(-0.3162278f, -0.9486833f))));
    let _e258 = c_1;
    let _e263 = highlight;
    c_1 = (_e258 + ((vec3<f32>(1f, 0.95f, 0.85f) * _e263) * 0.28f));
    let _e268 = c_1;
    return vec4<f32>(_e268.x, _e268.y, _e268.z, 1f);
}
