// Corner holder v2: round puck holding two plates in an L.
// One piece, print as-is (floor on bed), no supports. The bow springs are built in.
// Colors (preview): blue = body, orange = bow spring + spiked pressure head.
$fn = 200;

part = "assembly";     // "assembly" (colored preview) | "body" (export)

// --- Plates ---
plate_t  = 7.8;     // plate thickness (cutting board)
slot_clr = 0.5;     // slot clearance over plate thickness (not counting wall spikes)

// --- Grip spikes (pyramids: grip against pull-out AND sliding along the slot) ---
sp_p     = 1.6;     // head spike pitch
sp_h     = 0.8;     // head spike height (= pitch/2 -> 45deg facets, printable)
wsp_on   = true;    // spikes on the opposite (outer) slot wall too
wsp_p    = 1.6;     // wall spike pitch
wsp_h    = 0.6;     // wall spike height (slot is widened by this)
wsp_w    = 18;      // wall spike field length (centered on the head)
slot_w   = plate_t + slot_clr + (wsp_on ? wsp_h : 0);

// --- Material-saving window inside the L ---
win_on   = true;
ring_t   = 4;       // outer ring wall left around the window
pk_wall  = 3;       // wall left behind the spring pockets
rib_w    = 0;       // diagonal rib from the corner to the ring (0 = none)
flat_on  = true;    // cut the circle off with a straight wall across the window
flat_t   = 3 * 0.45; // straight wall thickness (3 lines)
win_r    = 3;       // window corner radius

// --- Body ---
R        = 42;      // body radius (D = 84)
floor_t  = 5;       // slot floor height = how much the plates are lifted
slot_d   = 28;      // slot depth
H        = floor_t + slot_d;
corner_wall = 5;    // sets slot position (c) from R
L_on     = true;    // cut away everything outside the L: tapered outer walls only
w_bot    = 6;       // outer wall thickness at the floor
w_top    = 3.5;     // outer wall thickness at the top (outer face leans in: no supports)
c        = (R - corner_wall) / sqrt(2);   // outer slot faces at x=-c / y=-c
r_open   = 1.5;     // removes thin wall slivers, rounds convex vertical edges
ch_top   = 1.0;     // top outer chamfer
ch_bot   = 0.6;     // bottom outer chamfer (elephant foot)
lead_in  = 1.0;     // slot mouth chamfer
relief_r = 0.8;     // relief at outer slot corner
groove_r = 0.8;     // relief groove along slot floor/wall junction (teardrop, no support)
step     = 0.2;     // layer height (stepped chamfers)

// --- Built-in bow spring (local coords: x along slot, +y toward slot, slot face at y=0) ---
// The bow is part of the body, clamped into the pocket end walls. A stop rib behind the
// crown limits travel: no snap-through, and hits bottom out on the body, not the spring.
Lc       = 42;      // bow span between the pocket end walls
xc       = 13.5;    // spring position along the arm (from corner origin)
t        = 1.4;     // bow thickness -> stiffness knob (force ~ t^3)
s        = 2.8;     // bow rise (centerline, crown vs ends)
setb     = 2.0;     // extra setback of the bow behind the slot face
gapf     = 1.2;     // (part of) bow end setback
gapr     = 1.2;     // gap between bow ends and pocket back wall
fil      = 0.5;     // clamp fillet radius (must stay < gaps/2)
nw       = 4;       // neck width (crown -> head)
hw       = 14;      // head width (along slot)
hd_base  = 1.2;     // head plate thickness behind the spikes
deflect  = 1.4;     // bow deflection with plate inserted -> preload knob
stop_w   = 3;       // stop rib width
stop_mg  = 0.5;     // extra travel past 'deflect' before the stop is hit
win_clr  = 0.6;     // clearance around the head where it passes the slot floor
E_petg   = 2000;    // MPa, only for the echoed rough estimate

eps = 0.01;

// --- Derived ---
y_in   = -c + slot_w;               // inner slot face of the x-arm
pk_d   = setb + gapf + t + gapr;      // pocket depth behind slot face
ye     = -(setb + gapf + t/2);        // bow end centerline
ycr    = ye + s;                    // crown centerline
Ra     = ((Lc/2)*(Lc/2) + s*s) / (2*s);
yc     = ycr - Ra;
pad_out = deflect + (slot_w - plate_t);  // head protrusion into empty slot
yf     = pad_out;                   // spike tips at rest
yfb    = yf - sp_h;
hb     = yfb - hd_base;             // head back
stop_y = ycr - t/2 - deflect - stop_mg;  // stop rib front face
y_pk   = y_in + pk_d;               // pocket back face (x-arm)
xw     = y_pk + pk_wall;            // window starts here (x and y)
chord_c = xw + sqrt(R*R - xw*xw);   // flat face: x + y = chord_c (meets circle at the pocket walls)
sigma_est = 12 * E_petg * deflect * t / (Lc * Lc);          // clamped straight beam, rough
force_est = 16 * E_petg * H * pow(t, 3) * deflect / pow(Lc, 3);

assert(hb >= ycr + t/2 + 0.8, "head too close to bow: raise deflect or lower s");
assert(stop_y > -pk_d + 0.5, "no room for the stop rib");
assert(deflect + stop_mg < 0.8 * s, "stop allows too much travel (snap-through risk)");
assert(fil < min(gapf, gapr) / 2, "fillet would close the gaps");
assert(xc - Lc/2 >= y_pk + 3, "pockets collide near corner");
assert(norm([xc + Lc/2, y_pk]) <= R - 3, "pocket too close to outer wall");
echo(slot_w = slot_w, H = H, pad_out = pad_out, stop_gap = deflect + stop_mg,
     sigma_est_MPa = sigma_est, force_est_N = force_est);

// ---------- helpers ----------
module both_arms() { children(); mirror([1, -1, 0]) children(); }

module ch_extrude(h, cb, ct) {
    nb = round(cb / step);
    nt = round(ct / step);
    for (i = [0 : nb - 1])
        translate([0, 0, i * step]) linear_extrude(step + eps)
            offset(delta = -(cb - (i + 1) * step)) children();
    translate([0, 0, cb]) linear_extrude(h - cb - ct) children();
    for (i = [0 : nt - 1])
        translate([0, 0, h - ct + i * step]) linear_extrude(step + (i < nt - 1 ? eps : 0))
            offset(delta = -(i + 1) * step) children();
}

// arc points for |x| <= hx at radius r around (0, yc)
function arcpts(r, hx, n = 80) = let(th = asin(hx / r))
    [for (i = [0 : n]) let(a = 90 - th + 2 * th * i / n) [r * cos(a), yc + r * sin(a)]];

// ---------- spring ----------
module bow2d() {   // extends 1 mm into the end walls
    hx = Lc/2 + 1;
    inner = arcpts(Ra - t/2, hx);
    polygon(concat(arcpts(Ra + t/2, hx), [for (i = [len(inner) - 1 : -1 : 0]) inner[i]]));
}
module neck2d() { translate([-nw/2, ycr]) square([nw, hb - ycr + eps]); }

// pocket void: cavity + window, minus bow/neck/stop, clamp corners filleted
module raw_void2d() {
    difference() {
        translate([-Lc/2, -pk_d]) square([Lc, pk_d + eps]);
        bow2d(); neck2d();
        translate([-stop_w/2, -pk_d - 1]) square([stop_w, stop_y + pk_d + 1]);
    }
}
module void2d() {   // fillets only at the clamped ends
    ez = 4;          // end zone length
    difference() { raw_void2d(); for (sx = [-1, 1]) translate([sx * (Lc/2 - ez/2) - ez/2, -50]) square([ez, 100]); }
    intersection() {
        offset(r = fil) offset(delta = -fil) raw_void2d();
        for (sx = [-1, 1]) translate([sx * (Lc/2 - ez/2) - ez/2, -50]) square([ez, 100]);
    }
}
module channel2d() { translate([-(hw/2 + win_clr), -eps]) square([hw + 2 * win_clr, pad_out + win_clr]); }

// circle with a 45deg pointed top: prints without support
module teardrop2d(r) { hull() { circle(r = r); translate([0, r * sqrt(2)]) square(eps, center = true); } }

// square pyramid, base in the XZ plane at y=0, tip at +y
module pyr(p, h) {
    hull() {
        translate([-p/2, -eps, -p/2]) cube([p, eps, p]);
        translate([0, h, 0]) cube(eps, center = true);
    }
}

module spike_field(w, h0, h1, p, h) {
    nx = floor(w / p); nz = floor((h1 - h0) / p);
    for (i = [0 : nx - 1], k = [0 : nz - 1])
        translate([-(nx * p)/2 + (i + 0.5) * p, 0, h0 + (k + 0.5) * p]) pyr(p, h);
}

module head3d() {
    y0 = -0.3;   // lead-in chamfer so the plate pushes the head back
    translate([-nw/2, ycr, 0]) cube([nw, hb - ycr + eps, H]);
    intersection() {
        union() {
            translate([-hw/2, hb, 0]) cube([hw, hd_base + eps, H]);
            translate([0, yfb, 0]) spike_field(hw, 0, H, sp_p, sp_h);
        }
        translate([-hw/2 - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(hw + 2)
            polygon([[-10, -10], [y0 + H + 10, -10], [y0, H], [-10, H]]);
    }
}

// ---------- body ----------
module slotL2d() { both_arms() translate([-c, -c]) square([2 * R, slot_w]); }

module walls2d() {
    offset(r = r_open) offset(delta = -r_open) difference() { circle(r = R); slotL2d(); }
}

module spring_place() { translate([xc, y_in, 0]) mirror([0, 1, 0]) children(); }

module body3d() {
    difference() {
        ch_extrude(H, ch_bot, ch_top) circle(r = R);
        translate([0, 0, floor_t]) linear_extrude(H) difference() { circle(r = R + 1); walls2d(); }
        both_arms() hull() {
            translate([-c, -c, H - lead_in]) linear_extrude(eps) square([2 * R, slot_w]);
            translate([-c, -c, H + eps]) linear_extrude(eps) offset(delta = lead_in) square([2 * R, slot_w]);
        }
        translate([-c, -c, floor_t - groove_r]) cylinder(r = relief_r, h = H);
        both_arms() for (yy = [-c, y_in])
            translate([-c, 0, 0]) rotate([90, 0, 90]) linear_extrude(2 * R)
                translate([yy, floor_t]) teardrop2d(groove_r);
        both_arms() spring_place() {
            translate([0, 0, -1]) linear_extrude(H + 2) void2d();
            translate([0, 0, -1]) linear_extrude(floor_t + 1 + eps) channel2d();
        }
        if (win_on) translate([0, 0, -1]) linear_extrude(H + 2) inner_win2d();
        if (L_on) outer_cut3d();
        if (flat_on) translate([0, 0, -1]) linear_extrude(H + 2)
            difference() { circle(r = R + 1); offset(r = r_open) offset(delta = -r_open) intersection() { circle(r = R); keep_half2d(chord_c); } }
    }
    both_arms() spring_place() head3d();
    if (wsp_on) both_arms() translate([xc, -c - eps, 0])
        spike_field(wsp_w, floor_t + 1, H - lead_in - 1, wsp_p, wsp_h);
}

// outer wall thickness at height z (linear taper)
function w_at(z) = w_bot + (w_top - w_bot) * z / H;

// everything outside the tapered L walls, incl. a 45deg corner cut keeping the wall thickness
module outer_cut3d() {
    z0 = -1; z1 = H + 1;
    both_arms() hull() for (z = [z0, z1])
        translate([-3 * R, -3 * R, z]) cube([6 * R, 3 * R - c - w_at(z), eps]);
    hull() for (z = [z0, z1])
        translate([0, 0, z]) linear_extrude(eps) rotate(45)
            translate([-(c * sqrt(2) + w_at(z)) - 4 * R, -2 * R]) square(4 * R);
}

// half-plane x + y <= k
module keep_half2d(k) { rotate(45) translate([k / sqrt(2) - 4 * R, -2 * R]) square(4 * R); }

module inner_win2d() {
    offset(r = win_r) offset(delta = -win_r) difference() {
        intersection() {
            if (flat_on) keep_half2d(chord_c - flat_t * sqrt(2)); else circle(r = R - ring_t);
            translate([xw, xw]) square(2 * R);
        }
        if (rib_w > 0) rotate(45) translate([-2 * R, -rib_w/2]) square([4 * R, rib_w]);
    }
}

// ---------- output ----------
module spring_zone3d() { both_arms() spring_place() translate([0, 0, -1]) linear_extrude(H + 2) {
    offset(delta = 0.05) bow2d(); neck2d(); translate([-hw/2, hb]) square([hw, 5]); } }

if (part == "body") body3d();
else {   // preview with the spring highlighted
    color("SteelBlue") difference() { body3d(); spring_zone3d(); }
    color("DarkOrange") intersection() { body3d(); spring_zone3d(); }
}
