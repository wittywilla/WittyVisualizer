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
    var t_2: f32;
    var swell: f32;
    var v_1: f32;
    var c_5: vec3<f32>;
    var bands: f32;
    var sheen: f32;
    var m: vec2<f32>;

    uv_5 = uv_4;
    let _e25 = uv_5;
    let _e26 = centred(_e25);
    p_10 = (_e26 * 1.3f);
    let _e30 = global.iTimes;
    t_2 = (_e30.y * 0.42f);
    let _e38 = lately(0.08f);
    let _e40 = global.iStyle;
    swell = (0.28f + ((0.55f * _e38) * _e40.x));
    let _e45 = p_10;
    let _e46 = swell;
    let _e49 = p_10;
    let _e53 = t_2;
    let _e56 = p_10;
    let _e60 = t_2;
    p_10 = (_e45 + ((_e46 * 0.5f) * vec2<f32>(sin(((_e49.y * 2.1f) + _e53)), cos(((_e56.x * 1.9f) - (_e60 * 0.8f))))));
    let _e68 = p_10;
    let _e72 = t_2;
    let _e75 = p_10;
    let _e79 = t_2;
    let _e85 = p_10;
    let _e87 = p_10;
    let _e92 = t_2;
    let _e98 = p_10;
    let _e103 = t_2;
    let _e107 = t_2;
    let _e116 = t_2;
    v_1 = (((sin(((_e68.x * 2.8f) + _e72)) + sin(((_e75.y * 3.4f) - (_e79 * 1.3f)))) + sin((((_e85.x + _e87.y) * 2.2f) + (_e92 * 0.7f)))) + sin(((length(((_e98 * vec2<f32>(1.3f, 0.9f)) + vec2<f32>(sin((_e103 * 0.3f)), cos((_e107 * 0.4f))))) * 5f) - (_e116 * 1.7f))));
    let _e123 = v_1;
    v_1 = ((_e123 * 0.25f) + 0.5f);
    let _e128 = v_1;
    let _e131 = global.iTimes;
    let _e136 = palette(((_e128 * 1.1f) + (_e131.y * 0.03f)));
    let _e137 = rose(_e136);
    c_5 = _e137;
    let _e139 = c_5;
    let _e143 = global.iStyle;
    let _e147 = evenly(_e139, 0.3f, (0.25f + (0.32f * _e143.y)));
    c_5 = _e147;
    let _e150 = v_1;
    let _e156 = lately(0.4f);
    bands = (0.5f + (0.5f * sin((((_e150 * 6.2831855f) * 3f) + (_e156 * 2f)))));
    let _e164 = c_5;
    let _e167 = bands;
    let _e172 = bands;
    let _e175 = global.iStyle;
    c_5 = (_e164 * mix((0.72f + (0.3f * _e167)), (0.8f + (0.2f * _e172)), _e175.y));
    let _e181 = v_1;
    let _e186 = t_2;
    sheen = pow((0.5f + (0.5f * sin((((_e181 * 6.2831855f) * 6f) + _e186)))), 14f);
    let _e194 = c_5;
    let _e196 = c_5;
    let _e201 = c_5;
    let _e206 = sheen;
    let _e211 = lately(0.75f);
    c_5 = (_e194 + ((((vec3(1f) - _e196) * (vec3(0.35f) + (0.65f * _e201))) * _e206) * (0.2f + (0.5f * _e211))));
    let _e216 = uv_5;
    m = (_e216 - vec2(0.5f));
    let _e221 = c_5;
    let _e224 = m;
    let _e225 = m;
    c_5 = (_e221 * (1f - (0.9f * dot(_e224, _e225))));
    let _e230 = c_5;
    return vec4<f32>(_e230.x, _e230.y, _e230.z, 1f);
}
