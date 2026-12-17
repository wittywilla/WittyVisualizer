const WIDE: f32 = 34f;

const DEEP: f32 = 34f;

fn land(x_14: f32, row_2: f32) -> vec3<f32> {
    var x_15: f32;
    var row_3: f32;
    var z: f32;
    var h: f32;

    x_15 = x_14;
    row_3 = row_2;
    let _e28 = row_3;
    let _e30 = row_3;
    z = (0.32f + (((_e28 / DEEP) * (_e30 / DEEP)) * 3.2f));
    let _e37 = x_15;
    let _e46 = row_3;
    let _e48 = history(((abs(((_e37 / WIDE) - 0.5f)) * 2f) * 0.75f), (_e46 / DEEP));
    h = _e48;
    let _e50 = x_15;
    let _e58 = h;
    let _e59 = h;
    let _e65 = global.iStyle;
    let _e71 = z;
    return vec3<f32>((((_e50 / WIDE) - 0.5f) * 3.1f), (-0.62f + (((_e58 * _e59) * 0.8f) * (0.6f + (0.6f * _e65.x)))), _e71);
}

fn scr(p_10: vec3<f32>) -> vec2<f32> {
    var p_11: vec3<f32>;

    p_11 = p_10;
    let _e25 = p_11;
    let _e27 = p_11;
    let _e32 = p_11;
    let _e34 = p_11;
    return vec2<f32>(((_e25.x / _e27.z) * 1.25f), ((_e32.y / _e34.z) + 0.26f));
}

fn rowZ(row_4: f32) -> f32 {
    var row_5: f32;

    row_5 = row_4;
    let _e26 = row_5;
    let _e28 = row_5;
    return (0.32f + (((_e26 / DEEP) * (_e28 / DEEP)) * 3.2f));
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
    let _e30 = a_6;
    w = ((0.0065f / max(_e30.z, 0.3f)) + 0.0012f);
    let _e38 = p_13;
    let _e39 = a_6;
    let _e40 = scr(_e39);
    let _e41 = b_3;
    let _e42 = scr(_e41);
    let _e43 = segment(_e38, _e40, _e42);
    let _e44 = w;
    r = (_e43 / _e44);
    let _e49 = r;
    let _e50 = r;
    g = max(0f, (1f - (_e49 * _e50)));
    let _e55 = a_6;
    let _e57 = b_3;
    high = (((_e55.y + _e57.y) * 0.5f) + 0.62f);
    let _e66 = global.iTimes;
    let _e71 = palette((0.55f + (_e66.y * 0.015f)));
    let _e73 = global.iTimes;
    let _e78 = palette((0.05f + (_e73.y * 0.015f)));
    let _e84 = high;
    tint = mix(_e71, (_e78 + vec3(0.3f)), vec3(smoothstep(0.02f, 0.5f, _e84)));
    let _e89 = tint;
    let _e94 = a_6;
    let _e98 = g;
    let _e100 = g;
    return ((((_e89 * 1.15f) * smoothstep(3.5f, 1f, _e94.z)) * _e98) * _e100);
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
    let _e25 = uv_5;
    sky = (_e25.y - 0.63f);
    let _e35 = global.iTimes;
    let _e40 = palette((0.62f + (_e35.y * 0.015f)));
    let _e43 = sky;
    c_1 = mix(vec3<f32>(0.015f, 0.02f, 0.05f), (_e40 * 0.42f), vec3(exp((-(abs(_e43)) * 7f))));
    let _e52 = sky;
    if (_e52 < 0f) {
        let _e55 = c_1;
        c_1 = (_e55 * 0.3f);
    }
    let _e58 = uv_5;
    let _e63 = global.iView;
    p_14 = ((_e58 - vec2<f32>(0.5f, 0.74f)) * vec2<f32>(_e63.z, 1f));
    let _e69 = p_14;
    r_1 = length(_e69);
    let _e74 = global.iBands;
    let _e77 = global.iStyle;
    size = (0.17f + ((0.02f * _e74.x) * _e77.x));
    let _e83 = p_14;
    let _e87 = global.iTimes;
    let _e93 = p_14;
    bands = step(0f, (sin(((_e83.y * 92f) + (_e87.x * 1.2f))) + ((_e93.y + 0.05f) * 18f)));
    let _e107 = global.iTimes;
    let _e112 = palette((0.02f + (_e107.y * 0.015f)));
    let _e119 = p_14;
    sun = mix(vec3<f32>(1f, 0.86f, 0.45f), (_e112 + vec3(0.1f)), vec3(smoothstep(0.12f, -0.15f, _e119.y)));
    let _e125 = size;
    let _e128 = size;
    let _e131 = r_1;
    let _e133 = bands;
    let _e136 = sky;
    disc = ((smoothstep((_e125 + 0.004f), (_e128 - 0.004f), _e131) * _e133) * step(0f, _e136));
    let _e140 = c_1;
    let _e141 = sun;
    let _e142 = disc;
    c_1 = mix(_e140, _e141, vec3(_e142));
    let _e145 = c_1;
    let _e146 = sun;
    let _e149 = r_1;
    let _e156 = sky;
    c_1 = (_e145 + (((_e146 * 0.09f) * exp((-(_e149) * 4.5f))) * step(0f, _e156)));
    let _e160 = uv_5;
    let _e161 = centred(_e160);
    q = _e161;
    loop {
        let _e165 = row_6;
        if !((_e165 < 34i)) {
            break;
        }
        {
            let _e172 = row_6;
            fr = f32(_e172);
            let _e175 = fr;
            let _e176 = rowZ(_e175);
            z0_ = _e176;
            let _e178 = fr;
            let _e181 = rowZ((_e178 + 1f));
            z1_ = _e181;
            let _e187 = z0_;
            let _e193 = z1_;
            lo = ((min((-0.64f / _e187), (-0.64f / _e193)) + 0.26f) - 0.03f);
            let _e202 = z0_;
            let _e205 = z1_;
            hi = ((max((0.36f / _e202), (0.36f / _e205)) + 0.26f) + 0.03f);
            let _e213 = q;
            let _e215 = lo;
            let _e217 = q;
            let _e219 = hi;
            if ((_e213.y < _e215) || (_e217.y > _e219)) {
                continue;
            }
            let _e222 = q;
            let _e226 = z0_;
            xa = (((((_e222.x / 1.25f) * _e226) / 3.1f) + 0.5f) * WIDE);
            let _e234 = q;
            let _e238 = z1_;
            xb = (((((_e234.x / 1.25f) * _e238) / 3.1f) + 0.5f) * WIDE);
            let _e246 = xa;
            let _e247 = xb;
            first = (floor(min(_e246, _e247)) - 1f);
            k = 0i;
            loop {
                let _e255 = k;
                if !((_e255 < 4i)) {
                    break;
                }
                {
                    let _e262 = first;
                    let _e263 = k;
                    x_16 = (_e262 + f32(_e263));
                    let _e267 = x_16;
                    let _e270 = x_16;
                    if ((_e267 < 0f) || (_e270 >= WIDE)) {
                        continue;
                    }
                    let _e273 = c_1;
                    let _e274 = q;
                    let _e275 = x_16;
                    let _e276 = fr;
                    let _e277 = land(_e275, _e276);
                    let _e278 = x_16;
                    let _e281 = fr;
                    let _e282 = land((_e278 + 1f), _e281);
                    let _e283 = wire(_e274, _e277, _e282);
                    c_1 = (_e273 + _e283);
                }
                continuing {
                    let _e259 = k;
                    k = (_e259 + 1i);
                }
            }
            k_1 = 0i;
            loop {
                let _e287 = k_1;
                if !((_e287 < 5i)) {
                    break;
                }
                {
                    let _e294 = first;
                    let _e295 = k_1;
                    x_17 = (_e294 + f32(_e295));
                    let _e299 = x_17;
                    let _e302 = x_17;
                    if ((_e299 < 0f) || (_e302 > WIDE)) {
                        continue;
                    }
                    let _e305 = c_1;
                    let _e306 = q;
                    let _e307 = x_17;
                    let _e308 = fr;
                    let _e309 = land(_e307, _e308);
                    let _e310 = x_17;
                    let _e311 = fr;
                    let _e314 = land(_e310, (_e311 + 1f));
                    let _e315 = wire(_e306, _e309, _e314);
                    c_1 = (_e305 + _e315);
                }
                continuing {
                    let _e291 = k_1;
                    k_1 = (_e291 + 1i);
                }
            }
        }
        continuing {
            let _e169 = row_6;
            row_6 = (_e169 + 1i);
        }
    }
    let _e317 = c_1;
    return vec4<f32>(_e317.x, _e317.y, _e317.z, 1f);
}
