fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var p_10: vec2<f32>;
    var r: f32;
    var a_5: f32;
    var c_1: vec3<f32>;
    var i_2: i32 = 0i;
    var n_2: f32;
    var radius: f32;
    var wobble: f32;
    var d: f32;
    var glow: f32;
    var heard: f32;

    uv_5 = uv_4;
    let _e23 = uv_5;
    let _e24 = centred(_e23);
    p_10 = _e24;
    let _e26 = p_10;
    r = length(_e26);
    let _e29 = p_10;
    let _e31 = p_10;
    a_5 = atan2(_e29.y, _e31.x);
    let _e45 = r;
    c_1 = mix(vec3<f32>(0.01f, 0.01f, 0.03f), vec3<f32>(0.03f, 0.02f, 0.07f), vec3(smoothstep(1.1f, 0f, _e45)));
    loop {
        let _e52 = i_2;
        if !((_e52 < 6i)) {
            break;
        }
        {
            let _e59 = i_2;
            n_2 = (f32(_e59) / 6f);
            let _e65 = n_2;
            let _e70 = global.iBands;
            let _e73 = global.iStyle;
            let _e78 = global.iTimes;
            let _e82 = n_2;
            radius = (((0.16f + (_e65 * 0.17f)) + ((0.05f * _e70.x) * _e73.x)) + (0.012f * sin(((_e78.y * 0.3f) + (_e82 * 6f)))));
            let _e91 = a_5;
            let _e93 = i_2;
            let _e97 = global.iTimes;
            let _e100 = n_2;
            let _e109 = global.iBands;
            let _e111 = global.iStyle;
            wobble = ((0.012f * sin(((_e91 * (3f + f32(_e93))) + (_e97.y * (0.25f + (_e100 * 0.2f)))))) * (0.4f + (_e109.y * _e111.x)));
            let _e117 = r;
            let _e118 = radius;
            let _e120 = wobble;
            d = abs(((_e117 - _e118) - _e120));
            let _e124 = d;
            let _e126 = d;
            let _e132 = d;
            glow = (exp(((-(_e124) * _e126) * 700f)) + ((0.35f * exp((-(_e132) * 18f))) * 0.25f));
            let _e143 = n_2;
            let _e147 = spectrum((0.05f + (_e143 * 0.6f)));
            heard = _e147;
            let _e149 = c_1;
            let _e151 = n_2;
            let _e155 = global.iTimes;
            let _e160 = palette(((0.3f + (_e151 * 0.45f)) + (_e155.y * 0.01f)));
            let _e161 = glow;
            let _e165 = heard;
            let _e167 = global.iStyle;
            let _e172 = global.iBands;
            c_1 = (_e149 + ((_e160 * _e161) * ((0.35f + ((0.9f * _e165) * _e167.x)) + (0.3f * _e172.w))));
        }
        continuing {
            let _e56 = i_2;
            i_2 = (_e56 + 1i);
        }
    }
    let _e178 = c_1;
    return vec4<f32>(_e178.x, _e178.y, _e178.z, 1f);
}
