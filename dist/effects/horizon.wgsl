const WIDE: f32 = 34f;

const DEEP: f32 = 34f;

const KEPT: vec2<f32> = vec2<f32>(36f, 70f);

fn kept(column: f32, row_2: f32) -> f32 {
    var column_1: f32;
    var row_3: f32;
    var at: vec2<f32>;
    var high: f32;
    var low: f32;

    column_1 = column;
    row_3 = row_2;
    let _e30 = column_1;
    let _e35 = row_3;
    at = vec2<f32>(((_e30 * 2f) + 0.5f), (_e35 + 0.5f));
    let _e40 = at;
    let _e41 = global.iView;
    let _e44 = prev((_e40 / _e41.xy));
    high = floor(((_e44.w * 255f) + 0.5f));
    let _e52 = at;
    let _e57 = global.iView;
    let _e60 = prev(((_e52 + vec2<f32>(1f, 0f)) / _e57.xy));
    low = (_e60.w * 255f);
    let _e65 = high;
    let _e68 = low;
    return (max((((_e65 * 256f) + _e68) - 256f), 0f) / 65279f);
}

fn keep(column_2: f32, row_4: f32) -> f32 {
    var column_3: f32;
    var row_5: f32;
    var hill: f32;
    var from_: f32 = 0f;
    var i_2: i32 = 0i;
    var s_1: f32;

    column_3 = column_2;
    row_5 = row_4;
    let _e30 = row_5;
    if (_e30 > 34.5f) {
        {
            let _e33 = row_5;
            row_5 = (_e33 - 35f);
            let _e36 = column_3;
            let _e41 = row_5;
            let _e44 = global.iTimes;
            let _e50 = noise(vec2<f32>(((_e36 * 0.45f) + 7f), ((_e41 * 0.42f) + (_e44.x * 0.294f))));
            hill = _e50;
            let _e52 = column_3;
            let _e53 = row_5;
            let _e54 = kept(_e52, _e53);
            let _e57 = hill;
            let _e65 = column_3;
            return ((_e54 * (0.55f + (0.95f * _e57))) * (0.68f + (0.32f * smoothstep(0f, 5f, _e65))));
        }
    }
    let _e72 = global.iView;
    let _e75 = prev((vec2(0.5f) / _e72.xy));
    if (_e75.w < 0.002f) {
        let _e79 = column_3;
        let _e83 = row_5;
        let _e85 = history(((_e79 / WIDE) * 1.5f), (_e83 / DEEP));
        return _e85;
    }
    let _e88 = row_5;
    if (_e88 < 0.5f) {
        {
            loop {
                let _e93 = i_2;
                if !((_e93 < 16i)) {
                    break;
                }
                {
                    let _e100 = i_2;
                    s_1 = ((f32(_e100) + 0.5f) / 16f);
                    let _e107 = from_;
                    let _e108 = column_3;
                    let _e112 = s_1;
                    let _e115 = history(((_e108 / WIDE) * 1.5f), (_e112 * 0.8f));
                    let _e118 = s_1;
                    from_ = (_e107 + ((_e115 * (1f - cos((6.2831855f * _e118)))) / 16f));
                }
                continuing {
                    let _e97 = i_2;
                    i_2 = (_e97 + 1i);
                }
            }
        }
    } else {
        {
            let _e126 = column_3;
            let _e127 = row_5;
            let _e130 = kept(_e126, (_e127 - 1f));
            from_ = _e130;
        }
    }
    let _e131 = column_3;
    let _e132 = row_5;
    let _e133 = kept(_e131, _e132);
    let _e134 = from_;
    let _e136 = global.iTimes;
    return mix(_e133, _e134, (1f - exp((-(_e136.z) * 8f))));
}

fn land(x_14: f32, row_6: f32) -> vec3<f32> {
    var x_15: f32;
    var row_7: f32;
    var z: f32;
    var h: f32;

    x_15 = x_14;
    row_7 = row_6;
    let _e31 = row_7;
    let _e33 = row_7;
    z = (0.32f + (((_e31 / DEEP) * (_e33 / DEEP)) * 3.2f));
    let _e40 = x_15;
    let _e46 = row_7;
    let _e49 = kept(abs((_e40 - 17f)), (_e46 + 35f));
    h = min(_e49, 1f);
    let _e53 = x_15;
    let _e61 = h;
    let _e62 = h;
    let _e68 = global.iStyle;
    let _e74 = z;
    return vec3<f32>((((_e53 / WIDE) - 0.5f) * 3.1f), (-0.62f + (((_e61 * _e62) * 0.8f) * (0.6f + (0.6f * _e68.x)))), _e74);
}

fn view(p_10: vec3<f32>) -> vec2<f32> {
    var p_11: vec3<f32>;

    p_11 = p_10;
    let _e28 = p_11;
    let _e30 = p_11;
    let _e33 = p_11;
    let _e35 = p_11;
    return vec2<f32>((_e28.x / _e30.z), ((_e33.y / _e35.z) + 0.26f));
}

fn rowZ(row_8: f32) -> f32 {
    var row_9: f32;

    row_9 = row_8;
    let _e29 = row_9;
    let _e31 = row_9;
    return (0.32f + (((_e29 / DEEP) * (_e31 / DEEP)) * 3.2f));
}

fn even(c_1: vec3<f32>) -> vec3<f32> {
    var c_2: vec3<f32>;
    var top: f32;
    var low_1: f32;
    var light: f32;
    var local: f32;
    var red: f32;

    c_2 = c_1;
    let _e28 = c_2;
    c_2 = max(_e28, vec3(0f));
    let _e32 = c_2;
    let _e34 = c_2;
    let _e37 = c_2;
    top = max(max(_e32.x, _e34.y), max(_e37.z, 0.001f));
    let _e43 = c_2;
    let _e44 = top;
    c_2 = (_e43 / vec3(_e44));
    let _e47 = c_2;
    let _e49 = c_2;
    let _e52 = c_2;
    low_1 = min(min(_e47.x, _e49.y), _e52.z);
    let _e56 = c_2;
    let _e57 = c_2;
    light = dot((_e56 * _e57), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e65 = c_2;
    if (_e65.x > 0.999f) {
        let _e70 = c_2;
        let _e72 = c_2;
        let _e76 = c_2;
        let _e78 = c_2;
        local = (((0.32f - (_e70.y * _e72.y)) - (_e76.z * _e78.z)) * 1.35f);
    } else {
        local = 0f;
    }
    let _e86 = local;
    red = _e86;
    let _e88 = c_2;
    let _e92 = light;
    let _e96 = red;
    c_2 = mix(_e88, vec3(1f), vec3(clamp(max(((0.46f - _e92) * 1.1f), _e96), 0f, 0.52f)));
    let _e103 = c_2;
    let _e105 = c_2;
    let _e108 = c_2;
    low_1 = min(min(_e103.x, _e105.y), _e108.z);
    let _e115 = c_2;
    let _e119 = low_1;
    c_2 = (vec3(1f) - ((vec3(1f) - _e115) * clamp((0.42f / max((1f - _e119), 0.001f)), 1f, 5f)));
    let _e129 = c_2;
    let _e130 = c_2;
    light = dot((_e129 * _e130), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e137 = c_2;
    let _e140 = light;
    return (_e137 * min(1f, sqrt((0.38f / _e140))));
}

fn wire(p_12: vec2<f32>, a_5: vec3<f32>, b_2: vec3<f32>) -> vec2<f32> {
    var p_13: vec2<f32>;
    var a_6: vec3<f32>;
    var b_3: vec3<f32>;
    var sa: vec2<f32>;
    var along: vec2<f32>;
    var to: vec2<f32>;
    var t_2: f32;
    var z_1: f32;
    var w: f32;
    var g: f32;

    p_13 = p_12;
    a_6 = a_5;
    b_3 = b_2;
    let _e32 = a_6;
    let _e33 = view(_e32);
    sa = _e33;
    let _e35 = b_3;
    let _e36 = view(_e35);
    let _e37 = sa;
    along = (_e36 - _e37);
    let _e40 = p_13;
    let _e41 = sa;
    to = (_e40 - _e41);
    let _e44 = to;
    let _e45 = along;
    let _e47 = along;
    let _e48 = along;
    t_2 = clamp((dot(_e44, _e45) / max(dot(_e47, _e48), 0.0000001f)), 0f, 1f);
    let _e57 = a_6;
    let _e59 = b_3;
    let _e61 = t_2;
    z_1 = mix(_e57.z, _e59.z, _e61);
    let _e65 = z_1;
    w = ((0.008125f / max(_e65, 0.3f)) + 0.0012f);
    let _e72 = to;
    let _e73 = along;
    let _e74 = t_2;
    to = (_e72 - (_e73 * _e74));
    let _e79 = to;
    let _e80 = to;
    let _e82 = w;
    let _e83 = w;
    g = max(0f, (1f - (dot(_e79, _e80) / (_e82 * _e83))));
    let _e89 = a_6;
    let _e91 = b_3;
    let _e93 = t_2;
    let _e99 = z_1;
    let _e101 = g;
    let _e103 = g;
    return vec2<f32>((mix(_e89.y, _e91.y, _e93) + 0.62f), ((smoothstep(3.5f, 1f, _e99) * _e101) * _e103));
}

fn effect(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var sky: f32;
    var c_3: vec3<f32>;
    var p_14: vec2<f32>;
    var r: f32;
    var size: f32;
    var bands: f32;
    var sun: vec3<f32>;
    var disc: f32;
    var NEAR: f32 = 0.15f;
    var q: vec2<f32>;
    var sum: f32 = 0f;
    var high_1: f32 = 0f;
    var top_1: f32;
    var row_10: i32 = 0i;
    var fr: f32;
    var z0_: f32;
    var z1_: f32;
    var lo: f32;
    var hi: f32;
    var xa: f32;
    var xb: f32;
    var x0_: f32;
    var corner0_: vec3<f32>;
    var corner1_: vec3<f32>;
    var k: i32;
    var x_16: f32;
    var local_1: vec2<f32>;
    var l: vec2<f32>;
    var g_1: f32;
    var last: f32;
    var k_1: i32;
    var x_17: f32;
    var local_2: vec3<f32>;
    var local_3: vec3<f32>;
    var l_1: vec2<f32>;
    var g_2: f32;
    var tint: vec3<f32>;
    var light_1: f32;
    var corner: f32 = 1f;
    var pixel: vec2<f32>;
    var v_1: f32;
    var high_2: f32;
    var local_4: f32;

    uv_5 = uv_4;
    let _e28 = uv_5;
    sky = (_e28.y - 0.63f);
    let _e38 = global.iTimes;
    let _e43 = palette((0.62f + (_e38.y * 0.015f)));
    let _e46 = sky;
    c_3 = mix(vec3<f32>(0.015f, 0.02f, 0.05f), (_e43 * 0.42f), vec3(exp((-(abs(_e46)) * 7f))));
    let _e55 = sky;
    if (_e55 < 0f) {
        let _e58 = c_3;
        c_3 = (_e58 * 0.3f);
    }
    let _e61 = uv_5;
    let _e66 = global.iView;
    p_14 = ((_e61 - vec2<f32>(0.5f, 0.74f)) * vec2<f32>(_e66.z, 1f));
    let _e72 = p_14;
    r = length(_e72);
    let _e77 = global.iBands;
    let _e80 = global.iStyle;
    size = (0.17f + ((0.02f * _e77.x) * _e80.x));
    let _e86 = p_14;
    let _e90 = global.iTimes;
    let _e96 = p_14;
    bands = step(0f, (sin(((_e86.y * 92f) + (_e90.x * 1.2f))) + ((_e96.y + 0.05f) * 18f)));
    let _e110 = global.iTimes;
    let _e115 = palette((0.02f + (_e110.y * 0.015f)));
    let _e122 = p_14;
    sun = mix(vec3<f32>(1f, 0.86f, 0.45f), (_e115 + vec3(0.1f)), vec3(smoothstep(0.12f, -0.15f, _e122.y)));
    let _e128 = size;
    let _e131 = size;
    let _e134 = r;
    let _e136 = bands;
    let _e139 = sky;
    disc = ((smoothstep((_e128 + 0.004f), (_e131 - 0.004f), _e134) * _e136) * step(0f, _e139));
    let _e143 = c_3;
    let _e144 = sun;
    let _e145 = disc;
    c_3 = mix(_e143, _e144, vec3(_e145));
    let _e148 = c_3;
    let _e149 = sun;
    let _e152 = r;
    let _e159 = sky;
    c_3 = (_e148 + (((_e149 * 0.09f) * exp((-(_e152) * 4.5f))) * step(0f, _e159)));
    let _e165 = uv_5;
    let _e166 = centred(_e165);
    q = (_e166 / vec2<f32>(1.25f, 1f));
    let _e178 = global.iStyle;
    top_1 = ((0.48f * (1f + _e178.x)) - 0.6f);
    loop {
        let _e187 = row_10;
        if !((_e187 < 34i)) {
            break;
        }
        {
            let _e194 = row_10;
            fr = f32(_e194);
            let _e197 = fr;
            let _e198 = rowZ(_e197);
            z0_ = _e198;
            let _e200 = fr;
            let _e203 = rowZ((_e200 + 1f));
            z1_ = _e203;
            let _e207 = z0_;
            let _e211 = z1_;
            lo = (min((-0.64f / _e207), (-0.64f / _e211)) + 0.23f);
            let _e217 = top_1;
            let _e218 = z0_;
            let _e220 = top_1;
            let _e221 = z1_;
            hi = (max((_e217 / _e218), (_e220 / _e221)) + 0.29f);
            let _e227 = q;
            let _e229 = lo;
            let _e231 = q;
            let _e233 = hi;
            if ((_e227.y < _e229) || (_e231.y > _e233)) {
                continue;
            }
            let _e236 = q;
            let _e238 = z0_;
            xa = ((((_e236.x * _e238) / 3.1f) + 0.5f) * WIDE);
            let _e246 = q;
            let _e248 = z1_;
            xb = ((((_e246.x * _e248) / 3.1f) + 0.5f) * WIDE);
            let _e256 = xa;
            let _e257 = NEAR;
            x0_ = floor((_e256 - _e257));
            let _e261 = x0_;
            let _e262 = fr;
            let _e263 = land(_e261, _e262);
            corner0_ = _e263;
            let _e265 = x0_;
            let _e268 = fr;
            let _e269 = land((_e265 + 1f), _e268);
            corner1_ = _e269;
            k = 0i;
            loop {
                let _e273 = k;
                if !((_e273 < 2i)) {
                    break;
                }
                {
                    let _e280 = x0_;
                    let _e281 = k;
                    x_16 = (_e280 + f32(_e281));
                    let _e285 = x_16;
                    let _e286 = xa;
                    let _e287 = NEAR;
                    if (_e285 > (_e286 + _e287)) {
                        break;
                    }
                    let _e290 = x_16;
                    let _e293 = x_16;
                    if ((_e290 >= 0f) && (_e293 < WIDE)) {
                        {
                            let _e296 = k;
                            if (_e296 == 0i) {
                                let _e299 = q;
                                let _e300 = corner0_;
                                let _e301 = corner1_;
                                let _e302 = wire(_e299, _e300, _e301);
                                local_1 = _e302;
                            } else {
                                let _e303 = q;
                                let _e304 = corner1_;
                                let _e305 = x_16;
                                let _e308 = fr;
                                let _e309 = land((_e305 + 1f), _e308);
                                let _e310 = wire(_e303, _e304, _e309);
                                local_1 = _e310;
                            }
                            let _e312 = local_1;
                            l = _e312;
                            let _e314 = l;
                            let _e316 = l;
                            g_1 = (_e314.y * _e316.y);
                            let _e320 = sum;
                            let _e321 = g_1;
                            sum = (_e320 + _e321);
                            let _e323 = high_1;
                            let _e324 = l;
                            let _e326 = g_1;
                            high_1 = (_e323 + (_e324.x * _e326));
                        }
                    }
                }
                continuing {
                    let _e277 = k;
                    k = (_e277 + 1i);
                }
            }
            let _e329 = xa;
            let _e330 = xb;
            let _e332 = NEAR;
            last = (max(_e329, _e330) + _e332);
            k_1 = 0i;
            loop {
                let _e337 = k_1;
                if !((_e337 < 6i)) {
                    break;
                }
                {
                    let _e344 = xa;
                    let _e345 = xb;
                    let _e347 = NEAR;
                    let _e350 = k_1;
                    x_17 = (ceil((min(_e344, _e345) - _e347)) + f32(_e350));
                    let _e354 = x_17;
                    let _e355 = last;
                    if (_e354 > _e355) {
                        break;
                    }
                    let _e357 = x_17;
                    let _e360 = x_17;
                    if ((_e357 >= 0f) && (_e360 <= WIDE)) {
                        {
                            let _e363 = q;
                            let _e364 = x_17;
                            let _e365 = x0_;
                            if (_e364 == _e365) {
                                let _e367 = corner0_;
                                local_3 = _e367;
                            } else {
                                let _e368 = x_17;
                                let _e369 = x0_;
                                if (_e368 == (_e369 + 1f)) {
                                    let _e373 = corner1_;
                                    local_2 = _e373;
                                } else {
                                    let _e374 = x_17;
                                    let _e375 = fr;
                                    let _e376 = land(_e374, _e375);
                                    local_2 = _e376;
                                }
                                let _e378 = local_2;
                                local_3 = _e378;
                            }
                            let _e380 = local_3;
                            let _e381 = x_17;
                            let _e382 = fr;
                            let _e385 = land(_e381, (_e382 + 1f));
                            let _e386 = wire(_e363, _e380, _e385);
                            l_1 = _e386;
                            let _e388 = l_1;
                            let _e390 = l_1;
                            g_2 = (_e388.y * _e390.y);
                            let _e394 = sum;
                            let _e395 = g_2;
                            sum = (_e394 + _e395);
                            let _e397 = high_1;
                            let _e398 = l_1;
                            let _e400 = g_2;
                            high_1 = (_e397 + (_e398.x * _e400));
                        }
                    }
                }
                continuing {
                    let _e341 = k_1;
                    k_1 = (_e341 + 1i);
                }
            }
        }
        continuing {
            let _e191 = row_10;
            row_10 = (_e191 + 1i);
        }
    }
    let _e403 = sum;
    if (_e403 > 0f) {
        {
            let _e407 = global.iTimes;
            let _e412 = palette((0.55f + (_e407.y * 0.015f)));
            let _e414 = global.iTimes;
            let _e419 = palette((0.05f + (_e414.y * 0.015f)));
            let _e422 = high_1;
            let _e423 = sum;
            let _e427 = global.iStyle;
            let _e435 = even(mix(_e412, _e419, vec3(min((smoothstep(0.02f, 0.5f, (_e422 / _e423)) + (0.25f * _e427.w)), 1f))));
            tint = _e435;
            let _e438 = sum;
            light_1 = min((1.1f * sqrt(_e438)), 1f);
            let _e444 = c_3;
            let _e445 = tint;
            let _e446 = light_1;
            c_3 = mix(_e444, _e445, vec3(_e446));
        }
    }
    let _e451 = uv_5;
    let _e452 = global.iView;
    pixel = floor((_e451 * _e452.xy));
    let _e457 = pixel;
    let _e463 = pixel;
    if ((_e457.x < 36f) && (_e463.y < 70f)) {
        {
            let _e470 = pixel;
            let _e475 = pixel;
            let _e477 = keep(floor((_e470.x * 0.5f)), _e475.y);
            v_1 = (floor((clamp(_e477, 0f, 1f) * 65279f)) + 256f);
            let _e487 = v_1;
            high_2 = floor((_e487 / 256f));
            let _e492 = pixel;
            if ((_e492.x - (floor((_e492.x / 2f)) * 2f)) < 0.5f) {
                let _e501 = high_2;
                local_4 = _e501;
            } else {
                let _e502 = v_1;
                let _e503 = high_2;
                local_4 = (_e502 - (_e503 * 256f));
            }
            let _e508 = local_4;
            corner = (_e508 / 255f);
        }
    }
    let _e511 = c_3;
    let _e512 = corner;
    return vec4<f32>(_e511.x, _e511.y, _e511.z, _e512);
}
