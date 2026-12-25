
    (() => {
      'use strict';

      const DURATION = 4.8;
      const preloader = document.getElementById('preloader');
      if (!preloader) return;
      const ORBIT = 67.5;
      const CENTER = 120;
      const TAU = Math.PI * 2;
      const $ = id => document.getElementById(id);
      const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

      let finished = false;
      const finish = () => {
        if (finished) return;
        finished = true;
        preloader.classList.add('hide');
        document.body.classList.add('loaded');
      };
      if (reducedMotion) {
        finish();
        return;
      }

      const el = {
        wrap: $('logoWrap'), opening: $('opening'), particles: $('particles'), ripple: $('ripple'),
        core: $('core'), coreAura: $('coreAuraCircle'),
        outerLeft: $('outerLeft'), outerRight: $('outerRight'), outerFull: $('outerFull'),
        trails: $('trails'), trailRight: $('trailRight'), trailLeft: $('trailLeft'),
        nodes: $('nodes'), nodeRight: $('nodeRight'), nodeLeft: $('nodeLeft'),
        nodeGlows: $('nodeGlows'), nodeGlowRight: $('nodeGlowRight'), nodeGlowLeft: $('nodeGlowLeft'),
        sweep: $('sweep')
      };

      const rings = [
        { base: $('ring1'), glow: $('ring1Glow'), head: $('head1'), radius: 36.25, width: 7.5, start: .55, duration: 1.10 },
        { base: $('ring2'), glow: $('ring2Glow'), head: $('head2'), radius: 56.25, width: 6.25, start: .82, duration: 1.14 }
      ];

      const clamp = (v, min = 0, max = 1) => Math.max(min, Math.min(max, v));
      const progress = (t, start, duration) => clamp((t - start) / duration);
      const smooth = x => { x = clamp(x); return x * x * (3 - 2 * x); };
      const smoother = x => { x = clamp(x); return x * x * x * (x * (x * 6 - 15) + 10); };
      const outExpo = x => { x = clamp(x); return x === 1 ? 1 : 1 - Math.pow(2, -10 * x); };
      const inOutQuint = x => { x = clamp(x); return x < .5 ? 16 * x ** 5 : 1 - Math.pow(-2 * x + 2, 5) / 2; };
      const outBack = (x, amount = 1.5) => { x = clamp(x); return 1 + (amount + 1) * (x - 1) ** 3 + amount * (x - 1) ** 2; };
      const setOpacity = (node, value) => {
        const opacity = String(clamp(value));
        node.style.opacity = opacity;
        node.setAttribute('opacity', opacity);
      };
      const point = (angle, radius = ORBIT) => {
        const a = angle * Math.PI / 180;
        return [CENTER + radius * Math.cos(a), CENTER + radius * Math.sin(a)];
      };
      const setCirclePosition = (node, xy) => {
        node.setAttribute('cx', xy[0].toFixed(3));
        node.setAttribute('cy', xy[1].toFixed(3));
      };
      const mixColor = (a, b, p) => `rgb(${a.map((v, i) => Math.round(v + (b[i] - v) * p)).join(',')})`;

      function arcPath(start, end, radius = 75) {
        const a = point(start, radius);
        const b = point(end, radius);
        const large = Math.abs(end - start) > 180 ? 1 : 0;
        const sweep = end >= start ? 1 : 0;
        return `M ${a[0].toFixed(3)} ${a[1].toFixed(3)} A ${radius} ${radius} 0 ${large} ${sweep} ${b[0].toFixed(3)} ${b[1].toFixed(3)}`;
      }

      function nodeAngle(t, direction) {
        return -90 + direction * 450 * inOutQuint(progress(t, 1.15, 1.90));
      }

      // Deterministic particles avoid different layouts on every replay.
      let seed = 29;
      const random = () => { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; };
      for (let i = 0; i < 24; i++) {
        const p = document.createElement('i');
        const angle = random() * TAU;
        const radius = 20 + random() * 30;
        p.className = 'particle';
        p.style.left = `${50 + Math.cos(angle) * radius}%`;
        p.style.top = `${47 + Math.sin(angle) * radius * .86}%`;
        p.style.opacity = String(.25 + random() * .65);
        p.style.transform = `scale(${.55 + random() * .85})`;
        p.style.setProperty('--duration', `${3.8 + random() * 3.6}s`);
        p.style.setProperty('--delay', `${-random() * 4}s`);
        el.particles.appendChild(p);
      }

      const trailSegments = { right: [], left: [] };
      for (const side of ['right', 'left']) {
        for (let i = 0; i < 28; i++) {
          const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
          path.setAttribute('stroke-width', (.5 + (i / 27) * 2.2).toFixed(2));
          (side === 'right' ? el.trailRight : el.trailLeft).appendChild(path);
          trailSegments[side].push(path);
        }
      }

      function renderRing(ring, t, index) {
        const raw = progress(t, ring.start, ring.duration);
        const p = inOutQuint(raw);
        const circumference = TAU * ring.radius;
        const scale = .74 + .26 * outExpo(raw);
        const opacity = smooth(progress(t, ring.start, .24));
        const settle = smooth(progress(t, 2.72, .72));
        const color = mixColor([172, 207, 255], [198, 208, 223], settle);
        const transform = `translate(120 120) scale(${scale.toFixed(4)}) rotate(-90) translate(-120 -120)`;

        for (const node of [ring.base, ring.glow]) {
          node.setAttribute('stroke-dasharray', circumference.toFixed(3));
          node.setAttribute('stroke-dashoffset', (circumference * (1 - p)).toFixed(3));
          node.setAttribute('transform', transform);
        }
        ring.base.setAttribute('stroke', color);
        setOpacity(ring.base, opacity);

        const headStrength = smooth(progress(t, ring.start, .16)) * (1 - smooth(progress(t, ring.start + ring.duration - .32, .32)));
        setOpacity(ring.glow, headStrength * .48);
        if (headStrength > .002) {
          const angle = -90 + 360 * p;
          const local = point(angle, ring.radius * scale);
          setCirclePosition(ring.head, local);
          setOpacity(ring.head, headStrength * .88);
        } else {
          setOpacity(ring.head, 0);
        }
      }

      function renderTrail(t, direction, paths) {
        const fade = 1 - smooth(progress(t, 2.92, .62));
        for (let i = 0; i < paths.length; i++) {
          const newer = Math.max(0, t - i * .012);
          const older = Math.max(0, t - (i + 1) * .012);
          const p1 = point(nodeAngle(older, direction));
          const p2 = point(nodeAngle(newer, direction));
          paths[i].setAttribute('d', `M ${p1[0].toFixed(2)} ${p1[1].toFixed(2)} L ${p2[0].toFixed(2)} ${p2[1].toFixed(2)}`);
          paths[i].setAttribute('opacity', String(Math.pow((i + 1) / paths.length, 2) * .78));
        }
        return fade;
      }

      function render(t) {
        t = clamp(t, 0, DURATION);

        const cardOpacity = smooth(progress(t, .06, .70));
        let iconScale = .86 + .14 * outExpo(progress(t, .02, 1.20));
        const lock = progress(t, 2.94, .68);
        if (lock > 0 && lock < 1) iconScale += .016 * Math.sin(Math.PI * lock) * (1 - .25 * lock);
        el.wrap.style.opacity = String(cardOpacity);
        el.wrap.style.transform = `translate(-50%, -50%) scale(${iconScale.toFixed(4)})`;
        setOpacity(el.opening, 1 - outExpo(progress(t, 0, .86)));

        const particleOpacity = smooth(progress(t, .30, .72)) * (1 - smooth(progress(t, 2.90, .70)));
        setOpacity(el.particles, particleOpacity * .42);

        const coreRaw = progress(t, .18, .84);
        const coreAlpha = smooth(progress(t, .16, .40));
        const coreScale = Math.max(0, outBack(coreRaw, 1.6));
        const coreColor = mixColor([180, 213, 255], [198, 208, 223], smooth(progress(t, 2.55, .85)));
        el.core.setAttribute('fill', coreColor);
        el.core.setAttribute('transform', `translate(120 120) scale(${coreScale.toFixed(4)}) translate(-120 -120)`);
        setOpacity(el.core, coreAlpha);
        setOpacity(el.coreAura, coreAlpha * (1 - smooth(progress(t, 2.20, .82))) * .85);

        rings.forEach((ring, index) => renderRing(ring, t, index));

        const nodeRaw = progress(t, 1.15, 1.90);
        const nodeP = inOutQuint(nodeRaw);
        const nodeAppear = smooth(progress(t, 1.10, .26));
        const halfSpan = Math.min(180, 450 * nodeP);
        if (halfSpan < 179.995) {
          el.outerRight.setAttribute('d', halfSpan > .001 ? arcPath(-90, -90 + halfSpan) : '');
          el.outerLeft.setAttribute('d', halfSpan > .001 ? arcPath(-90 - halfSpan, -90) : '');
          setOpacity(el.outerFull, 0);
          setOpacity(el.outerRight, nodeAppear);
          setOpacity(el.outerLeft, nodeAppear);
        } else {
          el.outerRight.setAttribute('d', '');
          el.outerLeft.setAttribute('d', '');
          setOpacity(el.outerFull, nodeAppear);
        }

        const right = point(nodeAngle(t, 1));
        const left = point(nodeAngle(t, -1));
        setCirclePosition(el.nodeRight, right);
        setCirclePosition(el.nodeLeft, left);
        setCirclePosition(el.nodeGlowRight, right);
        setCirclePosition(el.nodeGlowLeft, left);
        setOpacity(el.nodes, nodeAppear);

        const fadeRight = renderTrail(t, 1, trailSegments.right);
        const fadeLeft = renderTrail(t, -1, trailSegments.left);
        const trailFade = Math.min(fadeRight, fadeLeft) * smooth(progress(t, 1.10, .24));
        setOpacity(el.trails, trailFade);
        setOpacity(el.nodeGlows, nodeAppear * trailFade * .82);

        const sweepP = progress(t, 2.36, .88);
        if (sweepP > 0 && sweepP < 1) {
          el.sweep.setAttribute('transform', `translate(${(smoother(sweepP) * 470).toFixed(2)} 0)`);
          setOpacity(el.sweep, Math.sin(Math.PI * sweepP) * .18);
        } else {
          setOpacity(el.sweep, 0);
        }

        const rippleP = progress(t, 2.82, 1.20);
        if (rippleP > 0 && rippleP < 1) {
          el.ripple.style.opacity = String(.28 * (1 - smoother(rippleP)));
          el.ripple.style.transform = `translate(-50%, -50%) scale(${(1 + 1.75 * outExpo(rippleP)).toFixed(4)})`;
        } else {
          el.ripple.style.opacity = '0';
        }
      }

      let raf = 0;
      let startTime = 0;

      function tick(now) {
        const t = (now - startTime) / 1000;
        render(t);
        if (t < DURATION) raf = requestAnimationFrame(tick);
      }

      function play() {
        cancelAnimationFrame(raf);
        if (reducedMotion) {
          render(DURATION);
          return;
        }
        render(0);
        startTime = performance.now();
        raf = requestAnimationFrame(tick);
      }

      // Add ?t=1.8 to inspect any timeline frame without autoplay.
      const params = new URLSearchParams(location.search);
      if (params.has('t') && Number.isFinite(Number(params.get('t')))) {
        render(Number(params.get('t')));
      } else {
        play();
      }
      window.setTimeout(finish, DURATION * 1000 + 120);
    })();
  