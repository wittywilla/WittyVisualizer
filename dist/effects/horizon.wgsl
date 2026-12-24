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

fn even(c_1: vec3<f32>) -> vec3<f32> {
    var c_2: vec3<f32>;
    var top: f32;
    var low: f32;
    var light: f32;
    var local: f32;
    var red: f32;

    c_2 = c_1;
    let _e27 = c_2;
    c_2 = max(_e27, vec3(0f));
    let _e31 = c_2;
    let _e33 = c_2;
    let _e36 = c_2;
    top = max(max(_e31.x, _e33.y), max(_e36.z, 0.001f));
    let _e42 = c_2;
    let _e43 = top;
    c_2 = (_e42 / vec3(_e43));
    let _e46 = c_2;
    let _e48 = c_2;
    let _e51 = c_2;
    low = min(min(_e46.x, _e48.y), _e51.z);
    let _e55 = c_2;
    let _e56 = c_2;
    light = dot((_e55 * _e56), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e64 = c_2;
    if (_e64.x > 0.999f) {
        let _e69 = c_2;
        let _e71 = c_2;
        let _e75 = c_2;
        let _e77 = c_2;
        local = (((0.32f - (_e69.y * _e71.y)) - (_e75.z * _e77.z)) * 1.35f);
    } else {
        local = 0f;
    }
    let _e85 = local;
    red = _e85;
    let _e87 = c_2;
    let _e91 = light;
    let _e95 = red;
    c_2 = mix(_e87, vec3(1f), vec3(clamp(max(((0.46f - _e91) * 1.1f), _e95), 0f, 0.52f)));
    let _e102 = c_2;
    let _e104 = c_2;
    let _e107 = c_2;
    low = min(min(_e102.x, _e104.y), _e107.z);
    let _e114 = c_2;
    let _e118 = low;
    c_2 = (vec3(1f) - ((vec3(1f) - _e114) * clamp((0.42f / max((1f - _e118), 0.001f)), 1f, 5f)));
    let _e128 = c_2;
    let _e129 = c_2;
    light = dot((_e128 * _e129), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e136 = c_2;
    let _e139 = light;
    return (_e136 * min(1f, sqrt((0.38f / _e139))));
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
    let _e43 = to;
    let _e44 = along;
    let _e46 = along;
    let _e47 = along;
    t_2 = clamp((dot(_e43, _e44) / max(dot(_e46, _e47), 0.0000001f)), 0f, 1f);
    let _e56 = a_6;
    let _e58 = b_3;
    let _e60 = t_2;
    z_1 = mix(_e56.z, _e58.z, _e60);
    let _e64 = z_1;
    w = ((0.0065f / max(_e64, 0.3f)) + 0.0012f);
    let _e71 = to;
    let _e72 = along;
    let _e73 = t_2;
    to = (_e71 - (_e72 * _e73));
    let _e78 = to;
    let _e79 = to;
    let _e81 = w;
    let _e82 = w;
    g = max(0f, (1f - (dot(_e78, _e79) / (_e81 * _e82))));
    let _e88 = a_6;
    let _e90 = b_3;
    let _e92 = t_2;
    let _e98 = z_1;
    let _e100 = g;
    let _e102 = g;
    return vec2<f32>((mix(_e88.y, _e90.y, _e92) + 0.62f), ((smoothstep(3.5f, 1f, _e98) * _e100) * _e102));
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
    var NEAR: f32 = 0.12f;
    var q: vec2<f32>;
    var sum: f32 = 0f;
    var high: f32 = 0f;
    var top_1: f32;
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
    var l: vec2<f32>;
    var g_1: f32;
    var last: f32;
    var k_1: i32;
    var x_17: f32;
    var l_1: vec2<f32>;
    var g_2: f32;
    var tint: vec3<f32>;
    var light_1: f32;

    uv_5 = uv_4;
    let _e27 = uv_5;
    sky = (_e27.y - 0.63f);
    let _e37 = global.iTimes;
    let _e42 = palette((0.62f + (_e37.y * 0.015f)));
    let _e45 = sky;
    c_3 = mix(vec3<f32>(0.015f, 0.02f, 0.05f), (_e42 * 0.42f), vec3(exp((-(abs(_e45)) * 7f))));
    let _e54 = sky;
    if (_e54 < 0f) {
        let _e57 = c_3;
        c_3 = (_e57 * 0.3f);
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
    let _e142 = c_3;
    let _e143 = sun;
    let _e144 = disc;
    c_3 = mix(_e142, _e143, vec3(_e144));
    let _e147 = c_3;
    let _e148 = sun;
    let _e151 = r;
    let _e158 = sky;
    c_3 = (_e147 + (((_e148 * 0.09f) * exp((-(_e151) * 4.5f))) * step(0f, _e158)));
    let _e164 = uv_5;
    let _e165 = centred(_e164);
    q = (_e165 / vec2<f32>(1.25f, 1f));
    let _e177 = global.iStyle;
    top_1 = ((0.48f * (1f + _e177.x)) - 0.6f);
    loop {
        let _e186 = row_6;
        if !((_e186 < 34i)) {
            break;
        }
        {
            let _e193 = row_6;
            fr = f32(_e193);
            let _e196 = fr;
            let _e197 = rowZ(_e196);
            z0_ = _e197;
            let _e199 = fr;
            let _e202 = rowZ((_e199 + 1f));
            z1_ = _e202;
            let _e206 = z0_;
            let _e210 = z1_;
            lo = (min((-0.64f / _e206), (-0.64f / _e210)) + 0.23f);
            let _e216 = top_1;
            let _e217 = z0_;
            let _e219 = top_1;
            let _e220 = z1_;
            hi = (max((_e216 / _e217), (_e219 / _e220)) + 0.29f);
            let _e226 = q;
            let _e228 = lo;
            let _e230 = q;
            let _e232 = hi;
            if ((_e226.y < _e228) || (_e230.y > _e232)) {
                continue;
            }
            let _e235 = q;
            let _e237 = z0_;
            xa = ((((_e235.x * _e237) / 3.1f) + 0.5f) * WIDE);
            let _e245 = q;
            let _e247 = z1_;
            xb = ((((_e245.x * _e247) / 3.1f) + 0.5f) * WIDE);
            k = 0i;
            loop {
                let _e257 = k;
                if !((_e257 < 2i)) {
                    break;
                }
                {
                    let _e264 = xa;
                    let _e265 = NEAR;
                    let _e268 = k;
                    x_16 = (floor((_e264 - _e265)) + f32(_e268));
                    let _e272 = x_16;
                    let _e273 = xa;
                    let _e274 = NEAR;
                    if (_e272 > (_e273 + _e274)) {
                        break;
                    }
                    let _e277 = x_16;
                    let _e280 = x_16;
                    if ((_e277 >= 0f) && (_e280 < WIDE)) {
                        {
                            let _e283 = q;
                            let _e284 = x_16;
                            let _e285 = fr;
                            let _e286 = land(_e284, _e285);
                            let _e287 = x_16;
                            let _e290 = fr;
                            let _e291 = land((_e287 + 1f), _e290);
                            let _e292 = wire(_e283, _e286, _e291);
                            l = _e292;
                            let _e294 = l;
                            let _e296 = l;
                            g_1 = (_e294.y * _e296.y);
                            let _e300 = sum;
                            let _e301 = g_1;
                            sum = (_e300 + _e301);
                            let _e303 = high;
                            let _e304 = l;
                            let _e306 = g_1;
                            high = (_e303 + (_e304.x * _e306));
                        }
                    }
                }
                continuing {
                    let _e261 = k;
                    k = (_e261 + 1i);
                }
            }
            let _e309 = xa;
            let _e310 = xb;
            let _e312 = NEAR;
            last = (max(_e309, _e310) + _e312);
            k_1 = 0i;
            loop {
                let _e317 = k_1;
                if !((_e317 < 6i)) {
                    break;
                }
                {
                    let _e324 = xa;
                    let _e325 = xb;
                    let _e327 = NEAR;
                    let _e330 = k_1;
                    x_17 = (ceil((min(_e324, _e325) - _e327)) + f32(_e330));
                    let _e334 = x_17;
                    let _e335 = last;
                    if (_e334 > _e335) {
                        break;
                    }
                    let _e337 = x_17;
                    let _e340 = x_17;
                    if ((_e337 >= 0f) && (_e340 <= WIDE)) {
                        {
                            let _e343 = q;
                            let _e344 = x_17;
                            let _e345 = fr;
                            let _e346 = land(_e344, _e345);
                            let _e347 = x_17;
                            let _e348 = fr;
                            let _e351 = land(_e347, (_e348 + 1f));
                            let _e352 = wire(_e343, _e346, _e351);
                            l_1 = _e352;
                            let _e354 = l_1;
                            let _e356 = l_1;
                            g_2 = (_e354.y * _e356.y);
                            let _e360 = sum;
                            let _e361 = g_2;
                            sum = (_e360 + _e361);
                            let _e363 = high;
                            let _e364 = l_1;
                            let _e366 = g_2;
                            high = (_e363 + (_e364.x * _e366));
                        }
                    }
                }
                continuing {
                    let _e321 = k_1;
                    k_1 = (_e321 + 1i);
                }
            }
        }
        continuing {
            let _e190 = row_6;
            row_6 = (_e190 + 1i);
        }
    }
    let _e369 = sum;
    if (_e369 > 0f) {
        {
            let _e373 = global.iTimes;
            let _e378 = palette((0.55f + (_e373.y * 0.015f)));
            let _e380 = global.iTimes;
            let _e385 = palette((0.05f + (_e380.y * 0.015f)));
            let _e388 = high;
            let _e389 = sum;
            let _e394 = even(mix(_e378, _e385, vec3(smoothstep(0.02f, 0.5f, (_e388 / _e389)))));
            tint = _e394;
            let _e397 = sum;
            light_1 = min((1.1f * sqrt(_e397)), 1f);
            let _e403 = c_3;
            let _e404 = tint;
            let _e405 = light_1;
            c_3 = mix(_e403, _e404, vec3(_e405));
        }
    }
    let _e408 = c_3;
    return vec4<f32>(_e408.x, _e408.y, _e408.z, 1f);
}
