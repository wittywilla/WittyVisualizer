const WIDE: f32 = 34f;

const DEEP: f32 = 34f;

fn land(x_14: f32, row_2: f32) -> vec3<f32> {
    var x_15: f32;
    var row_3: f32;
    var z: f32;
    var h: f32;

    x_15 = x_14;
    row_3 = row_2;
    let _e30 = row_3;
    let _e32 = row_3;
    z = (0.32f + (((_e30 / DEEP) * (_e32 / DEEP)) * 3.2f));
    let _e39 = x_15;
    let _e48 = row_3;
    let _e50 = history(((abs(((_e39 / WIDE) - 0.5f)) * 2f) * 0.75f), (_e48 / DEEP));
    h = _e50;
    let _e52 = x_15;
    let _e60 = h;
    let _e61 = h;
    let _e67 = global.iStyle;
    let _e73 = z;
    return vec3<f32>((((_e52 / WIDE) - 0.5f) * 3.1f), (-0.62f + (((_e60 * _e61) * 0.8f) * (0.6f + (0.6f * _e67.x)))), _e73);
}

fn scr(p_10: vec3<f32>) -> vec2<f32> {
    var p_11: vec3<f32>;

    p_11 = p_10;
    let _e27 = p_11;
    let _e29 = p_11;
    let _e34 = p_11;
    let _e36 = p_11;
    return vec2<f32>(((_e27.x / _e29.z) * 1.25f), ((_e34.y / _e36.z) + 0.26f));
}

fn rowZ(row_4: f32) -> f32 {
    var row_5: f32;

    row_5 = row_4;
    let _e28 = row_5;
    let _e30 = row_5;
    return (0.32f + (((_e28 / DEEP) * (_e30 / DEEP)) * 3.2f));
}

fn wire(p_12: vec2<f32>, a_5: vec3<f32>, b_2: vec3<f32>) -> vec3<f32> {
    var p_13: vec2<f32>;
    var a_6: vec3<f32>;
    var b_3: vec3<f32>;
    var w: f32;
    var r: f32;
    var g: f32;
    var high: f32;
    var tint: vec3<f32>;

    p_13 = p_12;
    a_6 = a_5;
    b_3 = b_2;
    let _e32 = a_6;
    w = ((0.0065f / max(_e32.z, 0.3f)) + 0.0012f);
    let _e40 = p_13;
    let _e41 = a_6;
    let _e42 = scr(_e41);
    let _e43 = b_3;
    let _e44 = scr(_e43);
    let _e45 = segment(_e40, _e42, _e44);
    let _e46 = w;
    r = (_e45 / _e46);
    let _e51 = r;
    let _e52 = r;
    g = max(0f, (1f - (_e51 * _e52)));
    let _e57 = a_6;
    let _e59 = b_3;
    high = (((_e57.y + _e59.y) * 0.5f) + 0.62f);
    let _e68 = global.iTimes;
    let _e73 = palette((0.55f + (_e68.y * 0.015f)));
    let _e75 = global.iTimes;
    let _e80 = palette((0.05f + (_e75.y * 0.015f)));
    let _e86 = high;
    tint = mix(_e73, (_e80 + vec3(0.3f)), vec3(smoothstep(0.02f, 0.5f, _e86)));
    let _e91 = tint;
    let _e96 = a_6;
    let _e100 = g;
    let _e102 = g;
    return ((((_e91 * 1.15f) * smoothstep(3.5f, 1f, _e96.z)) * _e100) * _e102);
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var sky: f32;
    var c_1: vec3<f32>;
    var p_14: vec2<f32>;
    var r_1: f32;
    var size: f32;
    var bands: f32;
    var sun: vec3<f32>;
    var disc: f32;
    var q: vec2<f32>;
    var row_6: i32 = 0i;
    var fr: f32;
    var z0_: f32;
    var z1_: f32;
    var lo: f32;
    var hi: f32;
    var xa: f32;
    var xb: f32;
    var first: f32;
    var k: i32;
    var x_16: f32;
    var k_1: i32;
    var x_17: f32;

    uv_5 = uv_4;
    let _e27 = uv_5;
    sky = (_e27.y - 0.63f);
    let _e37 = global.iTimes;
    let _e42 = palette((0.62f + (_e37.y * 0.015f)));
    let _e45 = sky;
    c_1 = mix(vec3<f32>(0.015f, 0.02f, 0.05f), (_e42 * 0.42f), vec3(exp((-(abs(_e45)) * 7f))));
    let _e54 = sky;
    if (_e54 < 0f) {
        let _e57 = c_1;
        c_1 = (_e57 * 0.3f);
    }
    let _e60 = uv_5;
    let _e65 = global.iView;
    p_14 = ((_e60 - vec2<f32>(0.5f, 0.74f)) * vec2<f32>(_e65.z, 1f));
    let _e71 = p_14;
    r_1 = length(_e71);
    let _e76 = global.iBands;
    let _e79 = global.iStyle;
    size = (0.17f + ((0.02f * _e76.x) * _e79.x));
    let _e85 = p_14;
    let _e89 = global.iTimes;
    let _e95 = p_14;
    bands = step(0f, (sin(((_e85.y * 92f) + (_e89.x * 1.2f))) + ((_e95.y + 0.05f) * 18f)));
    let _e109 = global.iTimes;
    let _e114 = palette((0.02f + (_e109.y * 0.015f)));
    let _e121 = p_14;
    sun = mix(vec3<f32>(1f, 0.86f, 0.45f), (_e114 + vec3(0.1f)), vec3(smoothstep(0.12f, -0.15f, _e121.y)));
    let _e127 = size;
    let _e130 = size;
    let _e133 = r_1;
    let _e135 = bands;
    let _e138 = sky;
    disc = ((smoothstep((_e127 + 0.004f), (_e130 - 0.004f), _e133) * _e135) * step(0f, _e138));
    let _e142 = c_1;
    let _e143 = sun;
    let _e144 = disc;
    c_1 = mix(_e142, _e143, vec3(_e144));
    let _e147 = c_1;
    let _e148 = sun;
    let _e151 = r_1;
    let _e158 = sky;
    c_1 = (_e147 + (((_e148 * 0.09f) * exp((-(_e151) * 4.5f))) * step(0f, _e158)));
    let _e162 = uv_5;
    let _e163 = centred(_e162);
    q = _e163;
    loop {
        let _e167 = row_6;
        if !((_e167 < 34i)) {
            break;
        }
        {
            let _e174 = row_6;
            fr = f32(_e174);
            let _e177 = fr;
            let _e178 = rowZ(_e177);
            z0_ = _e178;
            let _e180 = fr;
            let _e183 = rowZ((_e180 + 1f));
            z1_ = _e183;
            let _e189 = z0_;
            let _e195 = z1_;
            lo = ((min((-0.64f / _e189), (-0.64f / _e195)) + 0.26f) - 0.03f);
            let _e204 = z0_;
            let _e207 = z1_;
            hi = ((max((0.36f / _e204), (0.36f / _e207)) + 0.26f) + 0.03f);
            let _e215 = q;
            let _e217 = lo;
            let _e219 = q;
            let _e221 = hi;
            if ((_e215.y < _e217) || (_e219.y > _e221)) {
                continue;
            }
            let _e224 = q;
            let _e228 = z0_;
            xa = (((((_e224.x / 1.25f) * _e228) / 3.1f) + 0.5f) * WIDE);
            let _e236 = q;
            let _e240 = z1_;
            xb = (((((_e236.x / 1.25f) * _e240) / 3.1f) + 0.5f) * WIDE);
            let _e248 = xa;
            let _e249 = xb;
            first = (floor(min(_e248, _e249)) - 1f);
            k = 0i;
            loop {
                let _e257 = k;
                if !((_e257 < 4i)) {
                    break;
                }
                {
                    let _e264 = first;
                    let _e265 = k;
                    x_16 = (_e264 + f32(_e265));
                    let _e269 = x_16;
                    let _e272 = x_16;
                    if ((_e269 < 0f) || (_e272 >= WIDE)) {
                        continue;
                    }
                    let _e275 = c_1;
                    let _e276 = q;
                    let _e277 = x_16;
                    let _e278 = fr;
                    let _e279 = land(_e277, _e278);
                    let _e280 = x_16;
                    let _e283 = fr;
                    let _e284 = land((_e280 + 1f), _e283);
                    let _e285 = wire(_e276, _e279, _e284);
                    c_1 = (_e275 + _e285);
                }
                continuing {
                    let _e261 = k;
                    k = (_e261 + 1i);
                }
            }
            k_1 = 0i;
            loop {
                let _e289 = k_1;
                if !((_e289 < 5i)) {
                    break;
                }
                {
                    let _e296 = first;
                    let _e297 = k_1;
                    x_17 = (_e296 + f32(_e297));
                    let _e301 = x_17;
                    let _e304 = x_17;
                    if ((_e301 < 0f) || (_e304 > WIDE)) {
                        continue;
                    }
                    let _e307 = c_1;
                    let _e308 = q;
                    let _e309 = x_17;
                    let _e310 = fr;
                    let _e311 = land(_e309, _e310);
                    let _e312 = x_17;
                    let _e313 = fr;
                    let _e316 = land(_e312, (_e313 + 1f));
                    let _e317 = wire(_e308, _e311, _e316);
                    c_1 = (_e307 + _e317);
                }
                continuing {
                    let _e293 = k_1;
                    k_1 = (_e293 + 1i);
                }
            }
        }
        continuing {
            let _e171 = row_6;
            row_6 = (_e171 + 1i);
        }
    }
    let _e319 = c_1;
    return vec4<f32>(_e319.x, _e319.y, _e319.z, 1f);
}
