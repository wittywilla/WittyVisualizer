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
    let _e25 = uv_5;
    let _e26 = centred(_e25);
    p_10 = _e26;
    let _e28 = p_10;
    r = length(_e28);
    let _e31 = p_10;
    let _e33 = p_10;
    a_5 = atan2(_e31.y, _e33.x);
    let _e47 = r;
    c_1 = mix(vec3<f32>(0.01f, 0.01f, 0.03f), vec3<f32>(0.03f, 0.02f, 0.07f), vec3(smoothstep(1.1f, 0f, _e47)));
    loop {
        let _e54 = i_2;
        if !((_e54 < 6i)) {
            break;
        }
        {
            let _e61 = i_2;
            n_2 = (f32(_e61) / 6f);
            let _e67 = n_2;
            let _e72 = global.iBands;
            let _e75 = global.iStyle;
            let _e80 = global.iTimes;
            let _e84 = n_2;
            radius = (((0.16f + (_e67 * 0.17f)) + ((0.05f * _e72.x) * _e75.x)) + (0.012f * sin(((_e80.y * 0.3f) + (_e84 * 6f)))));
            let _e93 = a_5;
            let _e95 = i_2;
            let _e99 = global.iTimes;
            let _e102 = n_2;
            let _e111 = global.iBands;
            let _e113 = global.iStyle;
            wobble = ((0.012f * sin(((_e93 * (3f + f32(_e95))) + (_e99.y * (0.25f + (_e102 * 0.2f)))))) * (0.4f + (_e111.y * _e113.x)));
            let _e119 = r;
            let _e120 = radius;
            let _e122 = wobble;
            d = abs(((_e119 - _e120) - _e122));
            let _e126 = d;
            let _e128 = d;
            let _e134 = d;
            glow = (exp(((-(_e126) * _e128) * 700f)) + ((0.35f * exp((-(_e134) * 18f))) * 0.25f));
            let _e145 = n_2;
            let _e149 = spectrum((0.05f + (_e145 * 0.6f)));
            heard = _e149;
            let _e151 = c_1;
            let _e153 = n_2;
            let _e157 = global.iTimes;
            let _e162 = palette(((0.3f + (_e153 * 0.45f)) + (_e157.y * 0.01f)));
            let _e163 = glow;
            let _e167 = heard;
            let _e169 = global.iStyle;
            let _e174 = global.iBands;
            c_1 = (_e151 + ((_e162 * _e163) * ((0.35f + ((0.9f * _e167) * _e169.x)) + (0.3f * _e174.w))));
        }
        continuing {
            let _e58 = i_2;
            i_2 = (_e58 + 1i);
        }
    }
    let _e180 = c_1;
    return vec4<f32>(_e180.x, _e180.y, _e180.z, 1f);
}
