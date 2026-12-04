// SHARED — EYWA web-kit `decor` (eywa-protocol-spec/web-kit/decor, DR-089).
// Edit upstream, then `npm run decor:sync`. Origin: Deezy Dental (515193eb, 70ba1343).
// Runtime of the seasonal Decor layer (snow + Santa's sleigh rig). Built as its own
// standalone bundle and injected by DecorLayer.astro 4 s after `load`, so none of it
// sits in the critical request chain. Schedule + colours: ./decor.config.ts.

import { DECOR_PRESETS, SNOW_COLORS } from './decor.config';
import { resolveActiveDecor, todayInBangkok, type DecorMotif, type SnowDensity } from './decor';

export function run() {
  const root = document.getElementById('decor-root');
  if (root) {
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)');
    const override = new URLSearchParams(location.search).get('decor');
    const locale = (document.documentElement.lang || 'th').toLowerCase(); // zh pages say "zh-CN"
    const active = resolveActiveDecor(DECOR_PRESETS, todayInBangkok(), locale, override);

    if (!active || mq.matches) {
      root.remove(); // off-season / reduced-motion → ship nothing
    } else {
      activate(root, active.density || 'medium', active.motifs);
    }

    // If the visitor enables reduced-motion mid-session, tear the overlay down
    // (stops the animations and the motif timer, not just hides it).
    mq.addEventListener('change', (e) => {
      if (e.matches) document.getElementById('decor-root')?.remove();
    });
  }
}

function activate(host: HTMLElement, density: SnowDensity, motifs: DecorMotif[]) {
  const SNOWFLAKE =
    '<path d="M10 4l2 1l2 -1" /><path d="M12 2v6.5l3 1.72" /><path d="M17.928 6.268l.134 2.232l1.866 1.232" /><path d="M20.66 7l-5.629 3.25l.01 3.458" /><path d="M19.928 14.268l-1.866 1.232l-.134 2.232" /><path d="M20.66 17l-5.629 -3.25l-2.99 1.738" /><path d="M14 20l-2 -1l-2 1" /><path d="M12 22v-6.5l-3 -1.72" /><path d="M6.072 17.732l-.134 -2.232l-1.866 -1.232" /><path d="M3.34 17l5.629 -3.25l-.01 -3.458" /><path d="M4.072 9.732l1.866 -1.232l.134 -2.232" /><path d="M3.34 7l5.629 3.25l2.99 -1.738" />';
  const COLORS = SNOW_COLORS;
  const base = density === 'light' ? 18 : density === 'heavy' ? 56 : 34;
  const count = window.matchMedia('(max-width: 767px)').matches ? Math.ceil(base / 2) : base;

  let flakes = '';
  for (let i = 0; i < count; i++) {
    const size = 11 + Math.floor(Math.random() * 12);
    const left = (Math.random() * 100).toFixed(2);
    const dur = (7 + Math.random() * 6).toFixed(1);
    const delay = (-Math.random() * 12).toFixed(1);
    const sway = Math.round(Math.random() * 60 - 30);
    const spin = (Math.floor(Math.random() * 5) * 100 + 120) * (Math.random() < 0.5 ? -1 : 1);
    const op = (0.5 + Math.random() * 0.45).toFixed(2);
    const col = COLORS[Math.floor(Math.random() * COLORS.length)];
    flakes += `<span class="decor-flake" style="left:${left}%;width:${size}px;height:${size}px;color:${col};opacity:${op};--sway:${sway}px;--spin:${spin}deg;animation-duration:${dur}s;animation-delay:${delay}s"><svg viewBox="0 0 24 24"><use href="#decor-flake-sym" /></svg></span>`;
  }

  host.innerHTML =
    `<svg width="0" height="0" aria-hidden="true" style="position:absolute;width:0;height:0;overflow:hidden"><symbol id="decor-flake-sym" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${SNOWFLAKE}</symbol></svg>` +
    `<div class="decor-snow">${flakes}</div>` +
    `<div id="decor-motif"></div>`;

  startMotif(motifs);
}

// ---- Santa's sleigh rig -------------------------------------------------------
// Art: "Reindeer on the run" Lottie (12 JPEG frames) → background removed, mirrored
// to face right, split into a reindeer layer and a sleigh(+Santa) layer; the reins
// were cut out and are redrawn here. Coordinates below are in the source frame's
// pixels (1000×600), measured by the split script.
const RIG = {
  sleigh: { box: [5, 43, 533, 455], src: '/images/decor/santa-sleigh.webp' },
  deer: { box: [478, 30, 476, 484], src: '/images/decor/santa-deer.webp' },
  // per frame: hand x, rein top y, rein bottom y, collar x, rein top y, rein bottom y
  reins: [[453,210,229,747,230,246],[406,206,223,686,219,240],[367,205,218,716,217,235],[375,204,220,742,212,212],
          [399,204,223,710,208,227],[371,204,223,684,202,223],[373,205,223,713,208,225],[395,205,222,738,213,228],
          [373,205,220,730,216,234],[375,205,219,731,222,239],[442,209,229,733,227,244],[442,209,229,733,227,244]],
  width: 954, // sleigh left .. reindeer nose
};

// Choreography (one crossing, then a 5–7 s gap, repeat):
//   run in until the sleigh is ~15% across → stop → a little hop → short stop →
//   trot out with a gentle wobble.
// Secondary motion is what makes it feel alive: the sleigh is towed through a
// damped spring (it lags when pulled, coasts on when the reindeer stops, so the
// reins go slack and sag), it pitches with acceleration, and every part bobs on
// its own phase instead of moving as one block.
function startMotif(motifs: DecorMotif[]) {
  const slot = document.getElementById('decor-motif');
  if (!slot || !motifs.includes('santa-sleigh')) return;

  const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
  const alive = () => slot.isConnected; // overlay torn down (e.g. reduced-motion) → stop
  const NS = 'http://www.w3.org/2000/svg';

  async function load(src: string) {
    const img = new Image();
    img.src = src; img.alt = ''; img.decoding = 'async';
    await img.decode();
    return img;
  }

  function part(img: HTMLImageElement) {
    const el = document.createElement('div');
    el.className = 'decor-part';
    el.appendChild(img);
    slot!.appendChild(el);
    return el;
  }

  async function build() {
    const [si, di] = await Promise.all([load(RIG.sleigh.src), load(RIG.deer.src)]);
    const svg = document.createElementNS(NS, 'svg');
    svg.setAttribute('class', 'decor-reins');
    svg.setAttribute('aria-hidden', 'true');
    const reins = [0, 1].map((k) => {
      const p = document.createElementNS(NS, 'path');
      p.setAttribute('fill', 'none');
      p.setAttribute('stroke', k ? '#7d1520' : '#a51d2a');
      p.setAttribute('stroke-linecap', 'round');
      svg.appendChild(p);
      return p;
    });
    const trail = document.createElement('div');
    trail.className = 'decor-trail';
    trail.innerHTML = '<i style="top:18%;width:34px;animation-delay:-.1s"></i><i style="top:46%;width:46px;animation-delay:-.32s"></i><i style="top:74%;width:28px;animation-delay:-.45s"></i>';
    slot!.appendChild(trail);
    slot!.appendChild(svg); // reins sit behind the reindeer, in front of the sleigh
    const sleigh = part(si);
    slot!.insertBefore(sleigh, svg);
    const deer = part(di);
    return { sleigh, deer, si, di, reins, trail };
  }

  type Rig = Awaited<ReturnType<typeof build>>;

  function cross(r: Rig) {
    return new Promise<void>((done) => {
      const vw = window.innerWidth;
      const k = (vw < 768 ? 140 : 195) / RIG.width; // source px → CSS px
      const H = 520 * k;
      slot!.style.height = `${H}px`;
      const [sx, sy, sw, sh] = RIG.sleigh.box;
      const [dx, dy, dw, dh] = RIG.deer.box;
      r.sleigh.style.cssText = `width:${sw * k}px;height:${sh * k}px;transform-origin:30% 96%`;
      r.deer.style.cssText = `width:${dw * k}px;height:${dh * k}px;transform-origin:55% 60%`;
      r.reins.forEach((p, i) => p.setAttribute('stroke-width', String(Math.max(1, (i ? 3.2 : 3.6) * k * 1.9))));
      r.trail.style.cssText = `width:${60 * k}px;height:${sh * k * 0.5}px`;

      const stopLead = Math.round(vw * 0.15) - sx * k; // sleigh's left edge at ~15%
      const startLead = -RIG.width * k - 30;
      const endLead = vw + 20;
      const T1 = 2.6, T2 = 0.9, T3 = 0.75, T4 = 0.45;
      const exitDist = endLead - stopLead;
      const T5 = Math.max(4.8, exitDist / 165);
      const nudge = 7 * k / 0.2; // the little step forward during the hop

      // lead (reindeer) path: returns x, leg speed (1 = run), hop lift
      const lead = (t: number) => {
        if (t < T1) { const u = t / T1, e = 1 - Math.pow(1 - u, 3);
          return { x: startLead + (stopLead - startLead) * e, legs: Math.max(0.15, 1 - u * u * u), hop: 0 }; }
        t -= T1;
        if (t < T2) return { x: stopLead, legs: 0, hop: 0 };
        t -= T2;
        if (t < T3) { const u = t / T3;
          return { x: stopLead + nudge * (u * u * (3 - 2 * u)), legs: 1, hop: Math.sin(Math.PI * Math.min(1, u * 1.6)) * 7 * k / 0.2 * (u < 0.625 ? 1 : 0) + (u >= 0.625 ? Math.sin(Math.PI * (u - 0.625) / 0.375) * 2.5 * k / 0.2 : 0) }; }
        t -= T3;
        if (t < T4) return { x: stopLead + nudge, legs: 0, hop: 0 };
        t -= T4;
        if (t < T5) { const u = t / T5, e = u < 0.25 ? 2 * u * u : u - 0.125; // ease in, then steady
          return { x: stopLead + nudge + (exitDist - nudge) * e / 0.875, legs: 0.55 + 0.3 * Math.min(1, u * 4), hop: 0 }; }
        return null;
      };

      // sleigh state (towed): position, velocity, smoothed pitch
      let Sx = startLead - 8, Sv = 0, pitch = 0, prevLeadX = startLead, leadV = 0;
      let frame = 0, phase = 0, t = 0, last = 0;
      const fw = (box: number[]) => box[2] * k;

      const tick = (now: number) => {
        if (!alive()) return done();
        const dt = last ? Math.min(1 / 30, (now - last) / 1000) : 1 / 60;
        last = now; t += dt;
        const L = lead(t);
        if (!L) { slot!.classList.remove('on'); return done(); }

        leadV = (L.x - prevLeadX) / dt; prevLeadX = L.x;
        // legs: 12 frames at 16 fps when running
        phase += dt * 16 * L.legs;
        frame = Math.floor(phase) % 12;
        const gait = (phase % 12) / 12 * Math.PI * 2; // one stride cycle

        // towed sleigh: soft spring toward the reindeer + ground friction; the reins
        // can't stretch, so it can never fall further behind than "taut"
        const a = 20 * (L.x - Sx) - 2.6 * Sv;
        Sv += a * dt; Sx += Sv * dt;
        let taut = false;
        if (Sx < L.x - 2) { Sx = L.x - 2; Sv = Math.max(Sv, leadV); taut = true; }
        pitch += ((taut ? -Math.min(6, Math.max(0, a) * 0.006) : Math.max(-2, Math.min(3, -a * 0.004))) - pitch) * Math.min(1, dt * 8);

        const speed = Math.min(1, Math.abs(Sv) / 320);
        const deerBob = -Math.abs(Math.sin(gait)) * 3 * k / 0.2 * Math.min(1, L.legs) - L.hop;
        const deerRot = Math.sin(gait + 0.6) * 2.2 * Math.min(1, L.legs) - Math.max(-3, Math.min(3, (leadV - Sv) * 0.01));
        const sleighBob = Math.sin(gait * 2 - 1.3) * 1.4 * k / 0.2 * speed;
        const sleighRot = pitch + Math.sin(gait * 2 - 2.1) * 1.3 * speed;

        r.deer.style.transform = `translate(${L.x + dx * k}px,${dy * k + deerBob}px) rotate(${deerRot}deg)`;
        r.sleigh.style.transform = `translate(${Sx + sx * k}px,${sy * k + sleighBob}px) rotate(${sleighRot}deg)`;
        r.di.style.transform = `translateX(${-frame * fw(RIG.deer.box)}px)`;
        r.si.style.transform = `translateX(${-frame * fw(RIG.sleigh.box)}px)`;
        r.trail.style.transform = `translate(${Sx + sx * k - 60 * k * 0.9}px,${sy * k + sh * k * 0.3 + sleighBob}px)`;
        r.trail.style.opacity = String(Math.max(0, speed - 0.25) * 1.4);

        // reins: hand (sleigh) → collar (reindeer). Anchors follow each part's own
        // bob + rotation. Slack = rest length − span; a parabola carrying that much
        // extra length sags by ~√(3·span·slack/8), plus a faint flutter at speed.
        const [hx, h1, h2, cx, c1, c2] = RIG.reins[frame];
        const at = (lx: number, ly: number, ox: number, oy: number, tx: number, ty: number, deg: number) => {
          const rad = deg * Math.PI / 180, c = Math.cos(rad), s = Math.sin(rad);
          const ux = lx - ox, uy = ly - oy;
          return [tx + ox + ux * c - uy * s, ty + oy + ux * s + uy * c];
        };
        const sTx = Sx + sx * k, sTy = sy * k + sleighBob, dTx = L.x + dx * k, dTy = dy * k + deerBob;
        const rest = (cx - hx) * k;
        r.reins.forEach((p, i) => {
          const [ax, ay] = at((hx - sx) * k, ((i ? h2 - 2 : h1 + 2) - sy) * k, 0.3 * sw * k, 0.96 * sh * k, sTx, sTy, sleighRot);
          const [bx, by] = at((cx - dx) * k, ((i ? c2 - 2 : c1 + 2) - dy) * k, 0.55 * dw * k, 0.6 * dh * k, dTx, dTy, deerRot);
          const span = Math.max(1, Math.hypot(bx - ax, by - ay));
          const slack = Math.max(0, rest - span);
          const sag = (Math.sqrt((3 * span * slack) / 8) + 0.6 + Math.sin(t * 13 + i) * 0.5 * speed) * (i ? 1.08 : 1);
          p.setAttribute('d', `M${ax.toFixed(1)} ${ay.toFixed(1)}Q${((ax + bx) / 2).toFixed(1)} ${((ay + by) / 2 + 2 * sag).toFixed(1)} ${bx.toFixed(1)} ${by.toFixed(1)}`);
        });

        requestAnimationFrame(tick);
      };
      slot!.classList.add('on');
      requestAnimationFrame(tick);
    });
  }

  async function loop() {
    let r: Rig;
    try { r = await build(); } catch { return; }
    while (alive()) {
      await cross(r);
      if (!alive()) return;
      await sleep(5000 + Math.random() * 2000); // 5–7 s off screen
    }
  }

  setTimeout(loop, 3000); // first crossing a few seconds after load
}

// Standalone entry: DecorLayer injects this file as a classic script after `load`.
run();
