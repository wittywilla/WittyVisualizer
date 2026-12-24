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

fn view(p_10: vec3<f32>) -> vec2<f32> {
    var p_11: vec3<f32>;

    p_11 = p_10;
    let _e27 = p_11;
    let _e29 = p_11;
    let _e32 = p_11;
    let _e34 = p_11;
    return vec2<f32>((_e27.x / _e29.z), ((_e32.y / _e34.z) + 0.26f));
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
    var sa: vec2<f32>;
    var along: vec2<f32>;
    var to: vec2<f32>;
    var len: f32;
    var t_2: f32;
    var across: f32;
    var g: f32;
    var high: f32;
    var tint: vec3<f32>;

    p_13 = p_12;
    a_6 = a_5;
    b_3 = b_2;
    let _e31 = a_6;
    let _e32 = view(_e31);
    sa = _e32;
    let _e34 = b_3;
    let _e35 = view(_e34);
    let _e36 = sa;
    along = (_e35 - _e36);
    let _e39 = p_13;
    let _e40 = sa;
    to = (_e39 - _e40);
    let _e43 = along;
    len = (length(_e43) + 0.00001f);
    let _e48 = to;
    let _e49 = along;
    let _e51 = len;
    let _e52 = len;
    t_2 = (dot(_e48, _e49) / (_e51 * _e52));
    let _e56 = t_2;
    let _e59 = t_2;
    if ((_e56 < 0f) || (_e59 > 1f)) {
        return vec3(0f);
    }
    let _e65 = to;
    let _e67 = along;
    let _e70 = to;
    let _e72 = along;
    let _e76 = len;
    let _e79 = a_6;
    across = ((((_e65.x * _e67.y) - (_e70.y * _e72.x)) / _e76) / ((0.0065f / max(_e79.z, 0.3f)) + 0.0012f));
    let _e89 = across;
    let _e90 = across;
    g = (1f - (_e89 * _e90));
    let _e94 = g;
    if (_e94 <= 0f) {
        return vec3(0f);
    }
    let _e99 = a_6;
    let _e101 = b_3;
    high = (((_e99.y + _e101.y) * 0.5f) + 0.62f);
    let _e110 = global.iTimes;
    let _e115 = palette((0.55f + (_e110.y * 0.015f)));
    let _e117 = global.iTimes;
    let _e122 = palette((0.05f + (_e117.y * 0.015f)));
    let _e128 = high;
    tint = mix(_e115, (_e122 + vec3(0.3f)), vec3(smoothstep(0.02f, 0.5f, _e128)));
    let _e133 = tint;
    let _e138 = a_6;
    let _e142 = g;
    let _e144 = g;
    return ((((_e133 * 1.15f) * smoothstep(3.5f, 1f, _e138.z)) * _e142) * _e144);
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var sky: f32;
    var c_1: vec3<f32>;
    var p_14: vec2<f32>;
    var r: f32;
    var size: f32;
    var bands: f32;
    var sun: vec3<f32>;
    var disc: f32;
    var NEAR: f32 = 0.12f;
    var q: vec2<f32>;
    var row_6: i32 = 0i;
    var fr: f32;
    var z0_: f32;
    var z1_: f32;
    var lo: f32;
    var hi: f32;
    var xa: f32;
    var xb: f32;
    var k: i32;
    var x_16: f32;
    var last: f32;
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
    r = length(_e71);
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
    let _e133 = r;
    let _e135 = bands;
    let _e138 = sky;
    disc = ((smoothstep((_e127 + 0.004f), (_e130 - 0.004f), _e133) * _e135) * step(0f, _e138));
    let _e142 = c_1;
    let _e143 = sun;
    let _e144 = disc;
    c_1 = mix(_e142, _e143, vec3(_e144));
    let _e147 = c_1;
    let _e148 = sun;
    let _e151 = r;
    let _e158 = sky;
    c_1 = (_e147 + (((_e148 * 0.09f) * exp((-(_e151) * 4.5f))) * step(0f, _e158)));
    let _e164 = uv_5;
    let _e165 = centred(_e164);
    q = (_e165 / vec2<f32>(1.25f, 1f));
    loop {
        let _e173 = row_6;
        if !((_e173 < 34i)) {
            break;
        }
        {
            let _e180 = row_6;
            fr = f32(_e180);
            let _e183 = fr;
            let _e184 = rowZ(_e183);
            z0_ = _e184;
            let _e186 = fr;
            let _e189 = rowZ((_e186 + 1f));
            z1_ = _e189;
            let _e193 = z0_;
            let _e197 = z1_;
            lo = (min((-0.64f / _e193), (-0.64f / _e197)) + 0.23f);
            let _e204 = z0_;
            let _e207 = z1_;
            hi = (max((0.36f / _e204), (0.36f / _e207)) + 0.29f);
            let _e213 = q;
            let _e215 = lo;
            let _e217 = q;
            let _e219 = hi;
            if ((_e213.y < _e215) || (_e217.y > _e219)) {
                continue;
            }
            let _e222 = q;
            let _e224 = z0_;
            xa = ((((_e222.x * _e224) / 3.1f) + 0.5f) * WIDE);
            let _e232 = q;
            let _e234 = z1_;
            xb = ((((_e232.x * _e234) / 3.1f) + 0.5f) * WIDE);
            k = 0i;
            loop {
                let _e244 = k;
                if !((_e244 < 2i)) {
                    break;
                }
                {
                    let _e251 = xa;
                    let _e252 = NEAR;
                    let _e255 = k;
                    x_16 = (floor((_e251 - _e252)) + f32(_e255));
                    let _e259 = x_16;
                    let _e260 = xa;
                    let _e261 = NEAR;
                    if (_e259 > (_e260 + _e261)) {
                        break;
                    }
                    let _e264 = x_16;
                    let _e267 = x_16;
                    if ((_e264 >= 0f) && (_e267 < WIDE)) {
                        let _e270 = c_1;
                        let _e271 = q;
                        let _e272 = x_16;
                        let _e273 = fr;
                        let _e274 = land(_e272, _e273);
                        let _e275 = x_16;
                        let _e278 = fr;
                        let _e279 = land((_e275 + 1f), _e278);
                        let _e280 = wire(_e271, _e274, _e279);
                        c_1 = (_e270 + _e280);
                    }
                }
                continuing {
                    let _e248 = k;
                    k = (_e248 + 1i);
                }
            }
            let _e282 = xa;
            let _e283 = xb;
            let _e285 = NEAR;
            last = (max(_e282, _e283) + _e285);
            k_1 = 0i;
            loop {
                let _e290 = k_1;
                if !((_e290 < 6i)) {
                    break;
                }
                {
                    let _e297 = xa;
                    let _e298 = xb;
                    let _e300 = NEAR;
                    let _e303 = k_1;
                    x_17 = (ceil((min(_e297, _e298) - _e300)) + f32(_e303));
                    let _e307 = x_17;
                    let _e308 = last;
                    if (_e307 > _e308) {
                        break;
                    }
                    let _e310 = x_17;
                    let _e313 = x_17;
                    if ((_e310 >= 0f) && (_e313 <= WIDE)) {
                        let _e316 = c_1;
                        let _e317 = q;
                        let _e318 = x_17;
                        let _e319 = fr;
                        let _e320 = land(_e318, _e319);
                        let _e321 = x_17;
                        let _e322 = fr;
                        let _e325 = land(_e321, (_e322 + 1f));
                        let _e326 = wire(_e317, _e320, _e325);
                        c_1 = (_e316 + _e326);
                    }
                }
                continuing {
                    let _e294 = k_1;
                    k_1 = (_e294 + 1i);
                }
            }
        }
        continuing {
            let _e177 = row_6;
            row_6 = (_e177 + 1i);
        }
    }
    let _e328 = c_1;
    return vec4<f32>(_e328.x, _e328.y, _e328.z, 1f);
}
