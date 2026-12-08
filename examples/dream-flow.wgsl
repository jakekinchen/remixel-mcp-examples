// Dream Flow creative shader from Remixel macOS revision 367d931a0bcbfc628173cd247895d5c6f91c4546.
// The website host supplies the preset defaults, scene time, authored pulse lane,
// and the interpolated Perform controls for the Preview canvas.
// remixel:wgsl-assembly:start

// remixel:wgsl-prelude:start version=1
struct PreviewUniforms {
  iResolution: vec2<f32>,
  beat: f32,
  iTime: f32,
  shape: vec4<f32>,
  paletteControls: vec4<f32>,
  glowDepth: f32,
};
@group(0) @binding(0) var<uniform> globals: PreviewUniforms;

const REMIXEL_TAU: f32 = 6.283185307179586;

fn remixel_sanitize_scalar(value: f32, fallback: f32) -> f32 {
  let invalid = value != value || abs(value) > 1e20;
  return select(value, fallback, invalid);
}

fn remixel_sanitize_color(color: vec3<f32>) -> vec3<f32> {
  return vec3<f32>(
    remixel_sanitize_scalar(color.x, 0.0),
    remixel_sanitize_scalar(color.y, 0.0),
    remixel_sanitize_scalar(color.z, 0.0),
  );
}

fn remixel_hash21(p: vec2<f32>) -> f32 {
  let q = remixel_sanitize_color(vec3<f32>(p, 0.0)).xy;
  return fract(sin(dot(q, vec2<f32>(127.1, 311.7))) * 43758.5453123);
}

fn remixel_hash31(p: vec3<f32>) -> f32 {
  let q = remixel_sanitize_color(p);
  return fract(sin(dot(q, vec3<f32>(127.1, 311.7, 74.7))) * 43758.5453123);
}

fn remixel_safe_normalize2(value: vec2<f32>) -> vec2<f32> {
  let lengthSquared = dot(value, value);
  if (lengthSquared <= 1e-12 || lengthSquared != lengthSquared || lengthSquared > 1e20) {
    return vec2<f32>(1.0, 0.0);
  }
  return value * inverseSqrt(lengthSquared);
}

fn remixel_rotate2(value: vec2<f32>, angle: f32) -> vec2<f32> {
  let safeAngle = remixel_sanitize_scalar(angle, 0.0);
  let c = cos(safeAngle);
  let s = sin(safeAngle);
  return vec2<f32>(c * value.x - s * value.y, s * value.x + c * value.y);
}

fn remixel_slider_intensity() -> f32 { return clamp(vec4<f32>(2.5901317684331797, 0.54, 0.5, 1.08).x, 0.1, 2.8); }
fn remixel_slider_motion() -> f32 { return clamp(vec4<f32>(2.5901317684331797, 0.54, 0.5, 1.08).y, 0.0, 1.0); }
fn remixel_slider_speed() -> f32 { return clamp(vec4<f32>(2.5901317684331797, 0.54, 0.5, 1.08).z, 0.0, 3.0); }
fn remixel_slider_contrast() -> f32 { return clamp(vec4<f32>(2.5901317684331797, 0.54, 0.5, 1.08).w, 0.0, 2.0); }
fn remixel_slider_brightness() -> f32 { return clamp(vec4<f32>(1.0, 1.04, 0.0, 0.0).x, 0.0, 2.0); }
fn remixel_slider_saturation() -> f32 { return clamp(vec4<f32>(1.0, 1.04, 0.0, 0.0).y, 0.0, 2.0); }
fn remixel_slider_hue_shift() -> f32 { return clamp(vec4<f32>(1.0, 1.04, 0.0, 0.0).z, -1.0, 1.0); }

fn remixel_audio_body() -> f32 { return clamp(0.0, 0.0, 1.0); }
fn remixel_audio_pulse() -> f32 { return clamp(globals.beat, 0.0, 1.0) * 0.68; }
fn remixel_audio_texture() -> f32 { return clamp(0.0, 0.0, 1.0); }
fn remixel_audio_lift() -> f32 { return clamp(0.0, 0.0, 1.0); }
fn remixel_audio_time_nudge() -> f32 { return clamp(0.0, 0.0, 0.2); }

fn remixel_linear_srgb_to_oklab(color: vec3<f32>) -> vec3<f32> {
  let safeColor = max(remixel_sanitize_color(color), vec3<f32>(0.0));
  let l = 0.4122214708 * safeColor.r + 0.5363325363 * safeColor.g + 0.0514459929 * safeColor.b;
  let m = 0.2119034982 * safeColor.r + 0.6806995451 * safeColor.g + 0.1073969566 * safeColor.b;
  let s = 0.0883024619 * safeColor.r + 0.2817188376 * safeColor.g + 0.6299787005 * safeColor.b;
  let lms = vec3<f32>(pow(max(l, 0.0), 1.0 / 3.0), pow(max(m, 0.0), 1.0 / 3.0), pow(max(s, 0.0), 1.0 / 3.0));
  return vec3<f32>(
    0.2104542553 * lms.x + 0.7936177850 * lms.y - 0.0040720468 * lms.z,
    1.9779984951 * lms.x - 2.4285922050 * lms.y + 0.4505937099 * lms.z,
    0.0259040371 * lms.x + 0.7827717662 * lms.y - 0.8086757660 * lms.z,
  );
}

fn remixel_oklab_to_linear_srgb(color: vec3<f32>) -> vec3<f32> {
  let l_ = color.x + 0.3963377774 * color.y + 0.2158037573 * color.z;
  let m_ = color.x - 0.1055613458 * color.y - 0.0638541728 * color.z;
  let s_ = color.x - 0.0894841775 * color.y - 1.2914855480 * color.z;
  let l = l_ * l_ * l_; let m = m_ * m_ * m_; let s = s_ * s_ * s_;
  return vec3<f32>(
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
  );
}

fn remixel_oklab_to_oklch(color: vec3<f32>) -> vec3<f32> {
  return vec3<f32>(color.x, length(color.yz), atan2(color.z, color.y));
}

fn remixel_oklch_to_oklab(color: vec3<f32>) -> vec3<f32> {
  return vec3<f32>(color.x, color.y * cos(color.z), color.y * sin(color.z));
}

fn remixel_aces_tonemap(color: vec3<f32>) -> vec3<f32> {
  let safe = max(remixel_sanitize_color(color), vec3<f32>(0.0));
  return clamp(safe * (2.51 * safe + vec3<f32>(0.03)) / (safe * (2.43 * safe + vec3<f32>(0.59)) + vec3<f32>(0.14)), vec3<f32>(0.0), vec3<f32>(1.0));
}

// apply_grade expects display-linear input: the scene owns its own
// normalization (tanh, 1-exp, ACES via remixel_aces_tonemap, iso-band
// promotion) because the compressor choice and its placement relative to
// audio strikes are authored creative decisions. Injecting a second ACES
// here lifted the whole corpus toward white (2026-07-13 regression:
// ACES raises midtones ~30-40%, and feedback presets lost their energy
// brakes when bounded finishers were canonicalized away).
fn apply_grade(color: vec3<f32>, contrast: f32, brightness: f32, saturation: f32, hueShift: f32) -> vec3<f32> {
  let mapped = max(remixel_sanitize_color(color), vec3<f32>(0.0));
  var lch = remixel_oklab_to_oklch(remixel_linear_srgb_to_oklab(mapped));
  let safeContrast = clamp(remixel_sanitize_scalar(contrast, 1.0), 0.0, 2.0);
  let safeBrightness = clamp(remixel_sanitize_scalar(brightness, 1.0), 0.0, 2.0);
  let safeSaturation = clamp(remixel_sanitize_scalar(saturation, 1.0), 0.0, 2.0);
  let safeHueShift = clamp(remixel_sanitize_scalar(hueShift, 0.0), -1.0, 1.0);
  lch.x = clamp((lch.x - 0.5) * max(0.2, safeContrast) + 0.5 + (safeBrightness - 1.0) * 0.18, 0.0, 1.08);
  lch.y = lch.y * clamp(0.3 + safeSaturation * 0.7, 0.0, 2.2);
  lch.z = lch.z + safeHueShift * REMIXEL_TAU;
  var graded = max(remixel_oklab_to_linear_srgb(remixel_oklch_to_oklab(lch)), vec3<f32>(0.0));
  // The generated entry owns the hue-preserving soft knee. Keeping it
  // outside this reusable grade avoids compressing legacy creative output
  // twice when a migrated preset still carries its authored finish.
  return clamp(remixel_sanitize_color(graded), vec3<f32>(0.0), vec3<f32>(1.0));
}

// remixel:declared-controls:start
fn remixel_param_fieldZoom() -> f32 {
  return clamp(1.0, 0.8, 1.25);
}

fn remixel_param_fieldX() -> f32 {
  return clamp(0.0, -0.2, 0.2);
}

fn remixel_param_fieldY() -> f32 {
  return clamp(0.0, -0.2, 0.2);
}

fn remixel_param_layerSpacing() -> f32 {
  return clamp(0.133, 0.1, 0.16);
}

fn remixel_param_foldStrength() -> f32 {
  return clamp(1.0, 0.75, 1.25);
}

fn remixel_param_breathAmount() -> f32 {
  return clamp(1.0, 0.5, 1.25);
}

fn remixel_param_threadStrength() -> f32 {
  return clamp(1.0, 0.5, 1.5);
}

fn remixel_param_auraAmount() -> f32 {
  return clamp(1.0, 0.5, 1.5);
}

fn remixel_param_sheenStrength() -> f32 {
  return clamp(1.0, 0.6, 1.4);
}

fn remixel_param_rimLight() -> f32 {
  return clamp(1.0, 0.6, 1.4);
}

fn remixel_param_breathRate() -> f32 {
  return clamp(1.0, 0, 1.8);
}

fn remixel_param_rotationRate() -> f32 {
  return clamp(1.0, 0, 1.8);
}

fn remixel_param_evolutionRate() -> f32 {
  return clamp(1.0, 0, 1.8);
}

fn remixel_param_surfaceRate() -> f32 {
  return clamp(1.0, 0, 1.8);
}

fn remixel_param_responseAmount() -> f32 {
  return clamp(1.0, 0, 1.3);
}

fn remixel_param_beatStrength() -> f32 {
  return clamp(1.0, 0, 1.3);
}

// Style controls follow the order used by the website's Perform timeline.
fn remixel_param_twist() -> f32 { return globals.shape.x; }
fn remixel_param_petalOrder() -> f32 { return globals.shape.y; }
fn remixel_param_facet() -> f32 { return globals.shape.z; }
fn remixel_param_ribbonBody() -> f32 { return globals.shape.w; }
fn remixel_param_palette() -> f32 { return globals.paletteControls.x; }
fn remixel_param_layerHue() -> f32 { return globals.paletteControls.y; }
fn remixel_param_spectralSheen() -> f32 { return globals.paletteControls.z; }
fn remixel_param_vivid() -> f32 { return globals.paletteControls.w; }
fn remixel_param_glowDepth() -> f32 { return globals.glowDepth; }

fn remixel_param_posterize() -> f32 { return 0.0; }
fn remixel_param_halftone() -> f32 { return 0.0; }
fn remixel_param_inkPrint() -> f32 { return 0.0; }
// remixel:declared-controls:end

// remixel:declared-voices:start
// voice:strike lane=pulse shaping=near_linear character=dominant
fn remixel_voice_strike() -> f32 {
  return clamp(clamp(remixel_audio_pulse(), 0.0, 1.0), 0.0, 1.0);
}

// voice:bed lane=body shaping=gentle_quadratic character=posture
fn remixel_voice_bed() -> f32 {
  return clamp(clamp(remixel_audio_body(), 0.0, 1.0) * (0.82 + 0.18 * clamp(remixel_audio_body(), 0.0, 1.0)), 0.0, 1.0);
}

// voice:shimmer lane=texture shaping=near_linear character=detail
fn remixel_voice_shimmer() -> f32 {
  return clamp(clamp(remixel_audio_texture(), 0.0, 1.0), 0.0, 1.0);
}

// voice:swell lane=lift shaping=near_linear character=lift
fn remixel_voice_swell() -> f32 {
  return clamp(clamp(remixel_audio_lift(), 0.0, 1.0), 0.0, 1.0);
}
// remixel:declared-voices:end
// remixel:wgsl-prelude:end

// remixel:wgsl-creative:start

const RX_RADIUS = 0.19;
const RX_WIDTH = 0.019;
const RX_WEAVE = 0.5;
const RX_RUNNEL = 1.35;
const RX_SHEEN = 5.0;
const RX_GLINT = 4.0;


// name: dream-flow
// description: Six layered iridescent silk ribbons evolve into a luminous folded-petal vortex.
// remixel_audio_features: semantic_reactive_flow via audioBody, audioPulse, audioTexture, audioLift

// Editing map: palette colors below; dream_flow_time freezes the shared clock;
// dream_flow_spine replaces radial fold displacement. The six-layer loop owns
// coverage, runnels, lighting and ordered compositing; audio is added after grade.
// Style sliders: twist, ribbon body, petal order and facet reshape the loop;
// layer hue, spectral sheen and glow depth relight it; dream_flow_develop owns
// Palette and Vivid; dream_flow_render_style owns the finished-image styles.

// Source palette, linear RGB before the authored exponential knee. These are
// compile-time edits, not runtime sliders. Surface/rim colors do not set masks.
// @remixel-component {"role":"palette","colorSpace":"linear RGB","frequency":"compile-time constant","sideEffects":"none","edits":["replace adjacent silk, rim and thread colors"],"dependencies":[]}
const SILK_SHADOW: vec3<f32> = vec3<f32>(0.08, 0.025, 0.28);
const SILK_IRIDESCENT: vec3<f32> = vec3<f32>(0.015, 0.48, 0.53);
const SILK_GLINT: vec3<f32> = vec3<f32>(0.95, 0.36, 0.075);
const SILK_THREAD: vec3<f32> = vec3<f32>(0.38, 0.95, 1.0);
const RIM_COOL: vec3<f32> = vec3<f32>(0.04, 0.8, 1.0);
const RIM_WARM: vec3<f32> = vec3<f32>(0.8, 0.32, 0.1);
const THREAD_EMISSION: vec3<f32> = vec3<f32>(0.08, 0.58, 0.85);

// Preserve the legacy control calibration: these reference values are offsets,
// not copies of the current builder defaults. The host owns runtime defaults.

const RAW_BASE_INTENSITY: f32 = 1.12;
const RAW_BASE_MOTION: f32 = 0.54;
const RAW_BASE_SPEED: f32 = 0.5;
const RAW_BASE_CONTRAST: f32 = 1.08;
const RAW_BASE_BRIGHTNESS: f32 = 1.0;
const RAW_BASE_SATURATION: f32 = 1.04;
const RAW_BASE_HUE_SHIFT: f32 = 0.0;
const AUTHORED_BASE_INTENSITY: f32 = 1.1555829035194178;
const AUTHORED_BASE_MOTION: f32 = 0.54;
const AUTHORED_BASE_SPEED: f32 = 0.5;
const AUTHORED_BASE_CONTRAST: f32 = 1.1038925970873787;
const AUTHORED_BASE_BRIGHTNESS: f32 = 0.7929308252427184;
const AUTHORED_BASE_SATURATION: f32 = 1.107430218446602;
const AUTHORED_BASE_HUE_SHIFT: f32 = 0.0;

fn remixel_shift_control(
    raw_value: f32,
    raw_baseline: f32,
    authored_baseline: f32,
    min_value: f32,
    max_value: f32,
) -> f32 {
    return clamp(raw_value + (authored_baseline - raw_baseline), min_value, max_value);
}

// @remixel-component {"role":"audio-response","sideEffects":"none","edits":["Neutral manual gains change existing emitted light only; clocks and ribbon coverage remain audio-free."]}
fn settled_audio_body_drive() -> f32 {
    let drive = remixel_voice_bed();
    return pow(drive, 0.88) * (0.66 + drive * 0.18) * remixel_param_responseAmount();
}

// @remixel-component {"role":"audio-response","sideEffects":"none","edits":["Neutral manual gains change existing emitted light only; clocks and ribbon coverage remain audio-free."]}
fn settled_audio_pulse_drive() -> f32 {
    // [audio] Preserve the authored ceiling without reshaping its envelope.
    return remixel_voice_strike() * 0.94 * remixel_param_responseAmount() * remixel_param_beatStrength();
}

// @remixel-component {"role":"audio-response","sideEffects":"none","edits":["Neutral manual gains change existing emitted light only; clocks and ribbon coverage remain audio-free."]}
fn settled_audio_texture_drive() -> f32 {
    let drive = remixel_voice_shimmer();
    return pow(drive, 0.88) * (0.62 + drive * 0.16) * remixel_param_responseAmount();
}

// @remixel-component {"role":"audio-response","sideEffects":"none","edits":["Neutral manual gains change existing emitted light only; clocks and ribbon coverage remain audio-free."]}
fn settled_audio_lift_drive() -> f32 {
    let drive = remixel_voice_swell();
    return pow(drive, 0.96) * (0.54 + drive * 0.12) * remixel_param_responseAmount();
}

struct FlowControls {
    intensity: f32,
    motion: f32,
    contrast: f32,
    brightness: f32,
    saturation: f32,
    hueShift: f32,
    timelineRate: f32,
}

struct FlowAudioState {
    bodyDrive: f32,
    pulseDrive: f32,
    textureDrive: f32,
    liftDrive: f32,
}

struct FlowSceneSample {
    color: vec3<f32>,
    // x: body plus co-located aura; y: tight edge. Both are clamped to 0..1.
    ribbonMasks: vec2<f32>,
}

fn dream_flow_voronoi_line(p: vec2<f32>, time: f32) -> f32 {
    let cell = floor(p);
    let local = fract(p) - vec2<f32>(0.5);
    var nearest = 4.0;
    var next = 4.0;
    for (var y: i32 = -1; y <= 1; y += 1) {
        for (var x: i32 = -1; x <= 1; x += 1) {
            let g = vec2<f32>(f32(x), f32(y));
            let h = vec2<f32>(
                remixel_hash21(cell + g + vec2<f32>(17.0, 3.0)),
                remixel_hash21(cell + g + vec2<f32>(5.0, 29.0)),
            );
            let wander = 0.5 + 0.38 * vec2<f32>(
                sin(time * 0.71 + h.x * REMIXEL_TAU),
                cos(time * 0.63 + h.y * REMIXEL_TAU),
            );
            let d = length(g + wander - local - vec2<f32>(0.5));
            if (d < nearest) {
                next = nearest;
                nearest = d;
            } else if (d < next) {
                next = d;
            }
        }
    }
    return 1.0 - smoothstep(0.015, 0.12, next - nearest);
}

fn resolve_flow_controls() -> FlowControls {
    let intensity = remixel_shift_control(remixel_slider_intensity(), RAW_BASE_INTENSITY, AUTHORED_BASE_INTENSITY, 0.1, 2.835582903519418);
    let motion = remixel_shift_control(remixel_slider_motion(), RAW_BASE_MOTION, AUTHORED_BASE_MOTION, 0.0, 1.0);
    let contrast = remixel_shift_control(remixel_slider_contrast(), RAW_BASE_CONTRAST, AUTHORED_BASE_CONTRAST, 0.0, 2.0238925970873786);
    let brightness = remixel_shift_control(remixel_slider_brightness(), RAW_BASE_BRIGHTNESS, AUTHORED_BASE_BRIGHTNESS, 0.0, 1.7929308252427184);
    let saturation = remixel_shift_control(remixel_slider_saturation(), RAW_BASE_SATURATION, AUTHORED_BASE_SATURATION, 0.0, 2.0674302184466022);
    let hue_shift = remixel_shift_control(remixel_slider_hue_shift(), RAW_BASE_HUE_SHIFT, AUTHORED_BASE_HUE_SHIFT, -1.0, 1.0);
    let speed = remixel_shift_control(remixel_slider_speed(), RAW_BASE_SPEED, AUTHORED_BASE_SPEED, 0.0, 3.0);
    let timeline_rate = 0.35 + max(0.05, min(3.0, speed)) * 1.35;
    return FlowControls(intensity, motion, contrast, brightness, saturation, hue_shift, timeline_rate);
}

fn resolve_flow_audio_state() -> FlowAudioState {
    return FlowAudioState(
        settled_audio_body_drive(),
        settled_audio_pulse_drive(),
        settled_audio_texture_drive(),
        settled_audio_lift_drive(),
    );
}

// The single shared clock advances all six ribbons, runnels and sheen. Speed=0
// still advances it: resolve_flow_controls preserves the authored minimum rate.
// @remixel-component {"role":"animation phase","units":"scaled host seconds","domain":"native_time in host seconds; timeline_rate from resolve_flow_controls","frequency":"per invocation","sideEffects":"none","edits":["freeze the entire silk sculpture at a specified scaled time"],"dependencies":[]}
fn dream_flow_time(native_time: f32, timeline_rate: f32) -> f32 {
    return native_time * timeline_rate;
}

// Radial centerline displacement, not a coordinate warp or an exact SDF. Returning
// radius bypasses these folds; width, breath, runnels and sheen remain animated.
// @remixel-component {"role":"deformation","coordinateSpace":"radial scene plane, normalized by resolution.y","units":"scene radius","domain":"radius from layer breath; motion from the mapped motion slider; petal/fold/migrating_fold are angular harmonics","bypass":"return radius","frequency":"per layer per invocation","sideEffects":"none","edits":["replace radial fold displacement"],"dependencies":[]}
fn dream_flow_spine(
    radius: f32, motion: f32, petal: f32, evolution: f32,
    fold: f32, migrating_fold: f32, breath: f32,
) -> f32 {
    return radius * (1.0 + motion * (0.22 * petal
        + 0.14 * evolution * fold + 0.075 * migrating_fold * breath));
}

// Turn a colour around the grey axis: the hue turns, the brightness stays.
fn dream_flow_turn_hue(color: vec3<f32>, angle: f32) -> vec3<f32> {
    let grey = vec3<f32>(0.57735027);
    let c = cos(angle);
    return color * c + cross(grey, color) * sin(angle) + grey * dot(grey, color) * (1.0 - c);
}

fn dream_flow_palette_share(position: f32, stop: f32) -> f32 {
    return max(1.0 - abs(position - stop), 0.0);
}

// Square radius (the max norm), so rings take straight facets and corners
// without any angle function.
fn dream_flow_facet_radius(p: vec2<f32>) -> f32 {
    let q = abs(p);
    return max(q.x, q.y);
}

// Palette stops as colour matrices on the summed ribbon light. Every silk,
// rim and thread colour is a fixed RGB constant mixed linearly into radiance,
// so one matrix recolours them all together: it sends the teal iridescence,
// orange glint and violet shadow to a stop's three key colours. Stop 0 is the
// identity (the authored palette).
// @remixel-component {"role":"palette","colorSpace":"linear RGB radiance before the authored exponential knee","units":"palette position 0..4","domain":"0 authored, 1 Ember, 2 Orchid, 3 Jade, 4 Moonlight","frequency":"once per invocation when Palette or Vivid is active","sideEffects":"none","edits":["change palette stops"],"dependencies":["dream_flow_palette_share"]}
fn dream_flow_palette_matrix(position: f32) -> mat3x3<f32> {
    let authored = mat3x3<f32>(vec3<f32>(1.0, 0.0, 0.0), vec3<f32>(0.0, 1.0, 0.0), vec3<f32>(0.0, 0.0, 1.0));
    let ember = mat3x3<f32>(vec3<f32>(0.8000, 0.6986, 0.2101), vec3<f32>(0.5610, 0.2715, -0.0163), vec3<f32>(0.5070, -0.1524, 0.0843));
    let orchid = mat3x3<f32>(vec3<f32>(0.6222, 0.7311, 0.7129), vec3<f32>(1.1042, 0.3766, -0.1351), vec3<f32>(0.1522, -0.1354, 0.9512));
    let jade = mat3x3<f32>(vec3<f32>(0.7904, 0.4848, 0.1012), vec3<f32>(0.3210, 0.8991, 0.0979), vec3<f32>(-0.2188, 0.2098, 0.2481));
    let moonlight = mat3x3<f32>(vec3<f32>(0.6339, 0.5677, 0.5594), vec3<f32>(0.9774, 1.1439, 1.2692), vec3<f32>(-0.0541, -0.0143, 0.1554));
    return authored * dream_flow_palette_share(position, 0.0)
        + ember * dream_flow_palette_share(position, 1.0)
        + orchid * dream_flow_palette_share(position, 2.0)
        + jade * dream_flow_palette_share(position, 3.0)
        + moonlight * dream_flow_palette_share(position, 4.0);
}

// The authored knee works per channel, so dense light bleaches toward white.
// Vivid compresses the brightest channel and scales the others with it, then
// deepens chroma, so overlapping silk keeps its colour.
// @remixel-component {"role":"finishing","colorSpace":"linear RGB radiance to display range","units":"blend amounts","domain":"called only when Palette or Vivid is non-neutral","frequency":"once per invocation","sideEffects":"none","edits":["change palette or vivid tone"],"dependencies":["dream_flow_palette_matrix"]}
fn dream_flow_develop(radiance: vec3<f32>, intensity: f32, position: f32, vivid: f32) -> vec3<f32> {
    let light = max(dream_flow_palette_matrix(position) * radiance, vec3<f32>(0.0)) * intensity;
    let bleached = vec3<f32>(1.0) - exp(-light);
    let peak = max(max(light.r, light.g), max(light.b, 1e-6));
    let hue_kept = light * ((1.0 - exp(-peak)) / peak);
    let toned = mix(bleached, hue_kept, vivid);
    let luma = dot(toned, vec3<f32>(0.2126, 0.7152, 0.0722));
    return clamp(vec3<f32>(luma) + (toned - vec3<f32>(luma)) * (1.0 + 1.4 * vivid), vec3<f32>(0.0), vec3<f32>(1.0));
}

// Rendering styles on the finished colour.
fn dream_flow_poster_bands(color: vec3<f32>, amount: f32) -> vec3<f32> {
    let peak = max(max(color.r, color.g), max(color.b, 1e-4));
    let x = sqrt(peak) * 3.0 + 0.35;
    let level = (floor(x) + smoothstep(0.9, 1.0, fract(x))) / 3.0;
    let stair = min(level * level, 1.0);
    return mix(color, color * (stair / peak), amount);
}

// Glowing halftone: a rotated dot screen whose dot size follows brightness.
fn dream_flow_halftone(color: vec3<f32>, frag_coord: vec2<f32>, resolution: vec2<f32>, amount: f32) -> vec3<f32> {
    let cell = max(resolution.y / 46.0, 3.0);
    let turned = vec2<f32>(frag_coord.x + frag_coord.y, frag_coord.y - frag_coord.x) * 0.70710678 / cell;
    let local = fract(turned) - vec2<f32>(0.5);
    let peak = max(max(color.r, color.g), max(color.b, 1e-4));
    let dot_radius = sqrt(peak) * 0.72;
    let soft = 1.2 / cell;
    let dot_mask = 1.0 - smoothstep(dot_radius - soft, dot_radius + soft, length(local));
    let ink = min(color / peak, vec3<f32>(1.0)) * min(peak * 1.6, 1.0);
    return mix(color, ink * dot_mask, amount);
}

// The paper comes in over the first third of the range; beyond that the
// amount deepens the ink, so midway values stay a crisp print.
fn dream_flow_ink_print(color: vec3<f32>, amount: f32) -> vec3<f32> {
    let paper = vec3<f32>(0.93, 0.89, 0.80);
    let density = 0.7 + 1.1 * amount;
    let inked = paper * (vec3<f32>(1.0) - min(color * density, vec3<f32>(1.0)));
    return mix(color, inked, smoothstep(0.0, 0.35, amount));
}

// @remixel-component {"role":"finishing","colorSpace":"display RGB after the grade and beat emission","units":"blend amounts 0..1","domain":"called only when a style is above zero","frequency":"once per invocation","sideEffects":"none","edits":["change rendering styles"],"dependencies":["dream_flow_poster_bands","dream_flow_halftone","dream_flow_ink_print"]}
fn dream_flow_render_style(graded: vec3<f32>, frag_coord: vec2<f32>, resolution: vec2<f32>) -> vec3<f32> {
    var styled = graded;
    let posterize = remixel_param_posterize();
    if (posterize > 0.0) {
        styled = dream_flow_poster_bands(styled, posterize);
    }
    let halftone = remixel_param_halftone();
    if (halftone > 0.0) {
        styled = dream_flow_halftone(styled, frag_coord, resolution, halftone);
    }
    let ink = remixel_param_inkPrint();
    if (ink > 0.0) {
        styled = dream_flow_ink_print(styled, ink);
    }
    return styled;
}

// Six analytic ribbon layers; keep the coupled kernel and accumulation order.
// @remixel-component {"role":"accumulated emission","coordinateSpace":"Y-adapted pixel coordinates converted to scene plane by resolution.y","colorSpace":"linear RGB with authored exponential knee","frequency":"per invocation, six ordered layers","sideEffects":"none","edits":["replace ribbon coverage, runnels or compositing"],"dependencies":["FlowControls","FlowSceneSample","dream_flow_time","dream_flow_spine","dream_flow_voronoi_line","remixel_safe_normalize2","SILK_SHADOW","SILK_IRIDESCENT","SILK_GLINT","SILK_THREAD","RIM_COOL","RIM_WARM","THREAD_EMISSION"]}
fn render_silk_vortex(
    frag_coord: vec2<f32>, resolution: vec2<f32>, native_time: f32,
    controls: FlowControls,
) -> FlowSceneSample {
    let t = dream_flow_time(native_time, controls.timelineRate);
    let p = ((2.0 * frag_coord - resolution) / resolution.y - vec2<f32>(remixel_param_fieldX(), remixel_param_fieldY()) * 2.0) / remixel_param_fieldZoom();
    let r = length(p);
    let a = remixel_safe_normalize2(p);
    let h2 = vec2<f32>(a.x * a.x - a.y * a.y, 2.0 * a.x * a.y);
    let h3 = vec2<f32>(h2.x * a.x - h2.y * a.y, h2.x * a.y + h2.y * a.x);
    let h5 = vec2<f32>(h3.x * h2.x - h3.y * h2.y, h3.x * h2.y + h3.y * h2.x);
    let evolution = 0.5 + 0.5 * sin(t * 0.37 * remixel_param_evolutionRate() + 0.65 * sin(t * 0.13 * remixel_param_evolutionRate()));
    let motion = (0.35 + controls.motion * 0.85) * remixel_param_foldStrength();
    let aa = 2.0 / resolution.y;
    var radiance = vec3<f32>(0.002, 0.004, 0.014);
    var masks = vec2<f32>(0.0);
    // Style sliders, read once; each is neutral at its default value.
    let twist = remixel_param_twist();
    let petal_order = remixel_param_petalOrder();
    let facet = remixel_param_facet();
    let ribbon_body = remixel_param_ribbonBody();
    let layer_hue = remixel_param_layerHue();
    let spectral_sheen = remixel_param_spectralSheen();
    let glow_depth = remixel_param_glowDepth();
    let h4 = vec2<f32>(h2.x * h2.x - h2.y * h2.y, 2.0 * h2.x * h2.y);
    let h6 = vec2<f32>(h3.x * h3.x - h3.y * h3.y, 2.0 * h3.x * h3.y);
    let h8 = vec2<f32>(h4.x * h4.x - h4.y * h4.y, 2.0 * h4.x * h4.y);
    let facet_radius = dream_flow_facet_radius(p);
    for (var i: i32 = 0; i < 6; i += 1) {
        let layer = f32(i);
        let breath = sin(t * 0.53 * remixel_param_breathRate() - layer * 0.72) * remixel_param_breathAmount();
        // Twist winds each ribbon's petals into a spiral that tightens outward.
        let phase = t * 0.32 * remixel_param_rotationRate() + layer * 0.83 + r * (1.8 + 0.7 * sin(t * 0.19))
            + 0.65 * sin(t * 0.41 - layer * 0.57) + twist * r * 9.0;
        let rotor = vec2<f32>(cos(phase), sin(phase));
        let petal = dot(h3, rotor);
        let fold = dot(h5, vec2<f32>(rotor.y, -rotor.x));
        let radius = (RX_RADIUS + layer * remixel_param_layerSpacing()) * (1.0 + 0.065 * breath);
        let migrating_fold = dot(h2, vec2<f32>(cos(t * 0.27 + layer), sin(t * 0.27 + layer)));
        // Petal Order blends the three-petal and five-fold harmonics toward six and eight.
        let petal_form = petal + petal_order * (dot(h6, rotor) - petal);
        let fold_form = fold + petal_order * (dot(h8, vec2<f32>(rotor.y, -rotor.x)) - fold);
        let spine = dream_flow_spine(radius, motion, petal_form, evolution, fold_form, migrating_fold, breath);
        // Ribbon Body: hairline threads below zero, broad overlapping sheets above.
        let width = (RX_WIDTH + layer * 0.007) * (1.0 + 0.38 * fold + 0.20 * breath) * exp2(ribbon_body * 1.7);
        // Facet straightens the round rings into squared, cornered frames.
        let d = r + facet * (facet_radius - r) - spine;
        let ribbon = 1.0 - smoothstep(width - aa, width + aa, abs(d));
        let edge = 1.0 - smoothstep(aa, aa + 0.006, abs(abs(d) - width));
        let face = clamp(d / max(width, 0.008), -1.0, 1.0);
        let weave = RX_WEAVE + 0.5 * sin(face * 19.0 + petal * 7.0 - t * 0.8 + layer);
        let runnel_domain = vec2<f32>(
            face * 2.7 + petal * 1.15 + layer * 0.31 + 0.55 * sin(t * 0.61 + fold * 2.0),
            r * 7.5 + fold * 1.4 - t * (0.44 + layer * 0.015) + 0.4 * migrating_fold,
        );
        let runnel = dream_flow_voronoi_line(runnel_domain * (RX_RUNNEL + layer * 0.08), t * remixel_param_surfaceRate() + layer * 0.47);
        let wave_cut = smoothstep(0.48, 0.86, 0.5 + 0.5 * sin(r * 13.0 + dot(h2, rotor) * 4.0 - t * 1.15 + layer));
        let living_thread = runnel * wave_cut * ribbon;
        let sheen = pow(max(0.0, 1.0 - abs(face - 0.32 * fold)), RX_SHEEN);
        let iridescence = smoothstep(-0.7, 0.8, fold + face * 0.65);
        var silk = mix(SILK_SHADOW, SILK_IRIDESCENT, iridescence);
        let glint = pow(max(0.0, petal * fold), RX_GLINT);
        silk = mix(silk, SILK_GLINT, glint * 0.8);
        silk = mix(silk, SILK_THREAD, living_thread * 0.32);
        let lighting = 0.23 + sheen * 1.2 * remixel_param_sheenStrength() + weave * 0.09 + living_thread * 0.58;
        var rim_color = mix(RIM_COOL, RIM_WARM, glint);
        // Layer Hue turns each ribbon a step further round the wheel; Spectral
        // Sheen runs a rainbow across each ribbon's face.
        let hue_turn = layer_hue * (layer - 2.5) * 0.9 + spectral_sheen * (face * 2.4 + fold * 1.6);
        if (hue_turn != 0.0) {
            silk = max(dream_flow_turn_hue(silk, hue_turn), vec3<f32>(0.0));
            rim_color = max(dream_flow_turn_hue(rim_color, hue_turn), vec3<f32>(0.0));
        }
        let electric_aura = exp(-abs(d) / (width + 0.032)) * living_thread * 0.075;
        let aura = exp(-abs(d) / (width + 0.018)) * (0.032 + electric_aura);
        // Glow Depth moves the light between the inner and outer ribbons.
        let depth_light = exp2(glow_depth * (2.5 - layer) * 1.1);
        radiance = radiance * (1.0 - ribbon * 0.94)
            + (silk * lighting * ribbon + rim_color * remixel_param_rimLight() * (edge * 0.68 + aura * remixel_param_auraAmount())
            + THREAD_EMISSION * living_thread * 0.16 * remixel_param_threadStrength()) * depth_light;
        // [audio] The body tier reaches the co-located aura, so thin ribbons
        // still carry a readable beat without brightening the empty background.
        let body_aura = exp(-abs(d) / (width + 0.028)) * 0.55;
        masks = masks * (1.0 - ribbon * 0.94) + vec2<f32>(max(ribbon, body_aura), edge);
    }
    var sample: FlowSceneSample;
    sample.color = vec3<f32>(1.0) - exp(-radiance * controls.intensity);
    let palette_position = remixel_param_palette();
    let vivid = remixel_param_vivid();
    if (palette_position > 0.0 || vivid > 0.0) {
        sample.color = dream_flow_develop(radiance, controls.intensity, palette_position, vivid);
    }
    sample.ribbonMasks = clamp(masks, vec2<f32>(0.0), vec2<f32>(1.0));
    return sample;
}

// Host adapter: preserve the Y conversion, controls/audio read order, creative
// grade and post-grade emission. The existing generated entry grades again;
// moving or removing either grade would change the shipped appearance.
// @remixel-component {"role":"entry and finishing","sideEffects":"none","edits":["Preserve the authored calibrated grade, localized audio emission, then the existing generated grade; do not collapse these stages."]}
fn remixel_scene(frag_coord: vec2<f32>) -> vec3<f32> {
    let scene_coord = vec2<f32>(frag_coord.x, globals.iResolution.y - frag_coord.y);
    let resolution = max(globals.iResolution.xy, vec2<f32>(1.0, 1.0));
    let controls = resolve_flow_controls();
    let audio = resolve_flow_audio_state();
    let scene = render_silk_vortex(scene_coord, resolution, globals.iTime, controls);
    var color = apply_grade(scene.color, controls.contrast, controls.brightness, controls.saturation, controls.hueShift);
    // [audio] The adaptive impact lane lands after the authored grade: a hot rib
    // strike plus a moderate surge across the visible ribbon body. Dense
    // music can hold the body posture without consuming this accent range.
    let ribbon_body_mask = scene.ribbonMasks.x;
    let ribbon_edge_mask = scene.ribbonMasks.y;
    let strike = audio.pulseDrive;
    let emission = vec3<f32>(0.24, 0.65, 0.85) * ribbon_body_mask
        * (strike * 1.5 + audio.bodyDrive * 0.12 + audio.liftDrive * 0.06)
        + vec3<f32>(0.35, 0.88, 1.00) * ribbon_edge_mask
        * (strike * 2.4 + audio.textureDrive * 0.09);
    color += max(vec3<f32>(0.98) - color, vec3<f32>(0.0))
        * (vec3<f32>(1.0) - exp(-emission));
    if (remixel_param_posterize() > 0.0 || remixel_param_halftone() > 0.0 || remixel_param_inkPrint() > 0.0) {
        color = dream_flow_render_style(color, frag_coord, resolution);
    }
    return color;
}

// remixel:wgsl-creative:end

// remixel:generated-entry:start
fn remixel_linear_to_srgb(color: vec3<f32>) -> vec3<f32> {
  let safe = max(remixel_sanitize_color(color), vec3<f32>(0.0));
  let cutoff = vec3<f32>(0.0031308);
  let higher = 1.055 * pow(safe, vec3<f32>(1.0 / 2.4)) - vec3<f32>(0.055);
  let lower = safe * 12.92;
  return select(higher, lower, safe <= cutoff);
}

fn remixel_soft_knee(color: vec3<f32>) -> vec3<f32> {
  let safe = max(remixel_sanitize_color(color), vec3<f32>(0.0));
  return safe / (vec3<f32>(1.0) + safe);
}


@fragment
fn fs_main(@builtin(position) position: vec4<f32>) -> @location(0) vec4<f32> {
  let resolution = max(globals.iResolution.xy, vec2<f32>(1.0, 1.0));
  let frag_coord = vec2<f32>(position.x, resolution.y - position.y);
  var color = remixel_scene(frag_coord);
  color = apply_grade(color, remixel_slider_contrast(), remixel_slider_brightness(), remixel_slider_saturation(), remixel_slider_hue_shift());
  color = remixel_soft_knee(color);

  var srgb = remixel_linear_to_srgb(color);
  let jitter = vec2<f32>(fract(globals.iTime * 61.7) * 289.3, fract(globals.iTime * 23.3) * 431.1);
  let grain = (remixel_hash21(frag_coord * 1.37 + jitter) - 0.5) * 0.006;
  srgb += vec3<f32>(grain) * (0.45 + 0.55 * dot(srgb, vec3<f32>(0.2126, 0.7152, 0.0722)));
  return vec4<f32>(clamp(srgb, vec3<f32>(0.0), vec3<f32>(1.0)), 1.0);
}
// remixel:generated-entry:end

// remixel:wgsl-assembly:end
// Fullscreen triangle in the browser's Preview canvas.
@vertex
fn vs_main(@builtin(vertex_index) index: u32) -> @builtin(position) vec4<f32> {
  let corners = array<vec2<f32>, 3>(vec2(-1.0, -1.0), vec2(3.0, -1.0), vec2(-1.0, 3.0));
  return vec4(corners[index], 0.0, 1.0);
}
