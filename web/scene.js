// 3D Boulder. Exposes makeScene(canvas, city) -> {paint(state), focus(b), pick, frame}
function makeScene(cv, C) {
  const T = THREE, r = new T.WebGLRenderer({ canvas: cv, antialias: true }), sc = new T.Scene(), cam = new T.PerspectiveCamera(38, 1, 20, 40000);
  r.setPixelRatio(Math.min(devicePixelRatio, 2));
  const SKY = new T.Color('#bfe0ee'), VX = 1.5, Z0 = 1580, t = C.terrain;
  sc.background = SKY; sc.fog = new T.Fog(SKY, 9000, 24000);
  const zAt = (x, y) => { const i = Math.max(0, Math.min(t.nx - 1.001, (x - t.w) / (t.e - t.w) * (t.nx - 1))), j = Math.max(0, Math.min(t.ny - 1.001, (y - t.s) / (t.n - t.s) * (t.ny - 1))), a = i | 0, b = j | 0, u = i - a, v = j - b, k = b * t.nx + a, z = t.z; return ((z[k] * (1 - u) + z[k + 1] * u) * (1 - v) + (z[k + t.nx] * (1 - u) + z[k + t.nx + 1] * u) * v - Z0) * VX };
  // land
  const g = new T.PlaneGeometry(1, 1, t.nx - 1, t.ny - 1), P = g.attributes.position, col = [], c = new T.Color();
  for (let j = 0; j < t.ny; j++) for (let i = 0; i < t.nx; i++) {
    const k = (t.ny - 1 - j) * t.nx + i, x = t.w + i / (t.nx - 1) * (t.e - t.w), y = t.n - j / (t.ny - 1) * (t.n - t.s), z = t.z[k];
    P.setXYZ(j * t.nx + i, x, (z - Z0) * VX, -y);
    const s = Math.abs(t.z[Math.min(k + 1, t.z.length - 1)] - z) / 40, up = Math.max(0, Math.min(1, (z - 1720) / 420));
    c.set('#cfc8a4').lerp(new T.Color('#587258'), up).lerp(new T.Color('#c0674a'), Math.min(.85, Math.max(0, s - .32) * 1.7));
    const n = Math.sin(i * 12.9 + j * 78.2) * .012; col.push(c.r + n, c.g + n, c.b + n);
  }
  g.setAttribute('color', new T.Float32BufferAttribute(col, 3)); g.computeVertexNormals();
  sc.add(new T.Mesh(g, new T.MeshLambertMaterial({ vertexColors: true }))); sc.add(new T.HemisphereLight('#f4fbff', '#a5916f', .72)); const sun = new T.DirectionalLight('#fff0d2', .62); sun.position.set(-3, 4, 2.4); sc.add(sun);
  const flat = (ls, w, colr, lift) => { const p = []; for (const l of ls) for (let i = 0; i + 3 < l.length; i += 2) { const [a, b, c2, d] = [l[i], l[i + 1], l[i + 2], l[i + 3]], L = Math.hypot(c2 - a, d - b) || 1, n = Math.ceil(L / 90), nx = -(d - b) / L * w, ny = (c2 - a) / L * w; for (let q = 0; q < n; q++) { const x1 = a + (c2 - a) * q / n, y1 = b + (d - b) * q / n, x2 = a + (c2 - a) * (q + 1) / n, y2 = b + (d - b) * (q + 1) / n, h1 = zAt(x1, y1) + lift, h2 = zAt(x2, y2) + lift; p.push(x1 + nx, h1, -y1 - ny, x1 - nx, h1, -y1 + ny, x2 + nx, h2, -y2 - ny, x1 - nx, h1, -y1 + ny, x2 - nx, h2, -y2 + ny, x2 + nx, h2, -y2 - ny) } } const q = new T.BufferGeometry(); q.setAttribute('position', new T.Float32BufferAttribute(p, 3)); sc.add(new T.Mesh(q, new T.MeshBasicMaterial({ color: colr, side: T.DoubleSide }))) };
  flat(C.road, 9, '#f3efe2', 5); flat(C.creek, 8, '#3f8fb5', 6);
  for (const l of C.lake) { const s = new T.Shape(); for (let i = 0; i < l.length; i += 2) i ? s.lineTo(l[i], l[i + 1]) : s.moveTo(l[i], l[i + 1]); const q = new T.ShapeGeometry(s), p = q.attributes.position; let m = 1e9; for (let i = 0; i < l.length; i += 2) m = Math.min(m, zAt(l[i], l[i + 1])); for (let i = 0; i < p.count; i++) p.setXYZ(i, p.getX(i), m + 7, -p.getY(i)); sc.add(new T.Mesh(q, new T.MeshBasicMaterial({ color: '#4f9dc0', side: T.DoubleSide }))) }
  // buildings: one mesh, state per building in a texture
  const B = C.b, N = B.ring.length, TW = 256, TH = Math.ceil(N / TW), px = new Uint8Array(TW * TH * 4), hx = new Float32Array(TW * TH * 4), pos = [], nor = [], top = [], id = [], area = new Float32Array(N), cen = new Float32Array(N * 2);
  for (let b = 0; b < N; b++) {
    const q = B.ring[b]; if (!q || q.length < 6) continue; const v = []; let x = 0, y = 0; for (let i = 0; i < q.length; i += 2) { x += q[i]; y += q[i + 1]; v.push(new T.Vector2(x / 2, y / 2)) }
    let a = T.ShapeUtils.area(v); if (a < 0) { v.reverse(); a = -a } area[b] = a; const n = v.length; for (const p of v) { cen[b * 2] += p.x / n; cen[b * 2 + 1] += p.y / n } const h = zAt(cen[b * 2], cen[b * 2 + 1]) - 2;
    const put = (p, tp, nx, ny, nz) => { pos.push(p.x, h, -p.y); nor.push(nx, ny, nz); top.push(tp); id.push(b) };
    for (let i = 0; i < n; i++) { const p = v[i], s = v[(i + 1) % n], L = p.distanceTo(s) || 1, nx = (s.y - p.y) / L, nz = (s.x - p.x) / L; put(p, 0, nx, 0, nz); put(s, 0, nx, 0, nz); put(s, 1, nx, 0, nz); put(p, 0, nx, 0, nz); put(s, 1, nx, 0, nz); put(p, 1, nx, 0, nz) }
    for (const f of T.ShapeUtils.triangulateShape(v, [])) for (const k of f) put(v[k], 1, 0, 1, 0);
  }
  const bg = new T.BufferGeometry(); bg.setAttribute('position', new T.Float32BufferAttribute(pos, 3)); bg.setAttribute('nn', new T.BufferAttribute(new Int8Array(nor.map(v => v * 127)), 3, true)); bg.setAttribute('top', new T.Float32BufferAttribute(top, 1)); bg.setAttribute('bid', new T.Float32BufferAttribute(id, 1));
  const tx = new T.DataTexture(px, TW, TH, T.RGBAFormat), th = new T.DataTexture(hx, TW, TH, T.RGBAFormat, T.FloatType); for (const q of [tx, th]) { q.minFilter = q.magFilter = T.NearestFilter; q.needsUpdate = true }
  const mat = new T.ShaderMaterial({ side: T.DoubleSide, uniforms: { tx: { value: tx }, th: { value: th }, sky: { value: SKY } }, vertexShader: `uniform sampler2D tx,th;attribute vec3 nn;attribute float top,bid;varying vec3 vc;varying float vd;void main(){vec2 u=vec2((mod(bid,${TW}.)+.5)/${TW}.,(floor(bid/${TW}.)+.5)/${TH}.);vec3 c=texture2D(tx,u).rgb;float h=texture2D(th,u).r;vec3 p=position;p.y+=top*h;vec3 L=normalize(vec3(-.55,.75,.42));float l=.62+.42*max(0.,dot(nn,L))+.10*nn.y-(1.-top)*.10;vc=c*l;vec4 m=modelViewMatrix*vec4(p,1.);vd=-m.z;gl_Position=projectionMatrix*m;}`, fragmentShader: `uniform vec3 sky;varying vec3 vc;varying float vd;void main(){gl_FragColor=vec4(mix(vc,sky,smoothstep(9000.,24000.,vd)),1.);}` });
  const mesh = new T.Mesh(bg, mat); mesh.frustumCulled = false; sc.add(mesh);
  const pin = new T.Mesh(new T.ConeGeometry(34, 150, 5), new T.MeshBasicMaterial({ color: '#e0218a' })); pin.rotation.x = Math.PI; pin.visible = false; sc.add(pin);
  const ctl = new T.OrbitControls(cam, cv); ctl.enableDamping = true; ctl.maxPolarAngle = 1.45; ctl.minDistance = 250; ctl.maxDistance = 14000; ctl.target.set(-300, 60, 300); cam.position.set(5200, 3300, 5200);
  let dirty = 3; ctl.addEventListener('change', () => dirty = 3);
  const size = () => { const w = cv.clientWidth, h = cv.clientHeight; if (w && h) { r.setSize(w, h, false); cam.aspect = w / h; cam.fov = w < h ? 52 : 38; cam.updateProjectionMatrix(); dirty = 3 } }; const ro = new ResizeObserver(size); ro.observe(cv); size();
  (function loop() { requestAnimationFrame(loop); ctl.update(); if (dirty > 0) { r.render(sc, cam); dirty-- } })();
  return { N, area, B, cen, paint(f) { for (let b = 0; b < N; b++) { const o = f(b); px[b * 4] = o[0]; px[b * 4 + 1] = o[1]; px[b * 4 + 2] = o[2]; hx[b * 4] = o[3] } tx.needsUpdate = th.needsUpdate = true; dirty = 3 }, mark(b) { pin.visible = b >= 0; if (b >= 0) { pin.position.set(cen[b * 2], zAt(cen[b * 2], cen[b * 2 + 1]) + 170, -cen[b * 2 + 1]) } dirty = 3 }, view(x, y, d) { ctl.target.set(x, zAt(x, y), -y); cam.position.set(x + d * .7, zAt(x, y) + d * .5, -y + d * .7); dirty = 3 } };
}
