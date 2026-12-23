local sqrt = math.sqrt
local PI = 3.141592653589793
local SM, DP = 4 * PI * PI, 365.24
local function body(x, y, z, vx, vy, vz, m) return {x=x, y=y, z=z, vx=vx*DP, vy=vy*DP, vz=vz*DP, mass=m*SM} end
local bodies = {
  body(0, 0, 0, 0, 0, 0, 1),
  body(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609),
  body(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726241164, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812),
  body(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298),
  body(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451),
}
local function advance(b, n, dt)
  for i = 1, n do
    local bi = b[i]
    local x, y, z, m = bi.x, bi.y, bi.z, bi.mass
    local vx, vy, vz = bi.vx, bi.vy, bi.vz
    for j = i + 1, n do
      local bj = b[j]
      local dx, dy, dz = x - bj.x, y - bj.y, z - bj.z
      local d2 = dx*dx + dy*dy + dz*dz
      local mag = dt / (sqrt(d2) * d2)
      local bm = bj.mass * mag
      vx, vy, vz = vx - dx*bm, vy - dy*bm, vz - dz*bm
      bm = m * mag
      bj.vx, bj.vy, bj.vz = bj.vx + dx*bm, bj.vy + dy*bm, bj.vz + dz*bm
    end
    bi.vx, bi.vy, bi.vz = vx, vy, vz
    bi.x, bi.y, bi.z = x + dt*vx, y + dt*vy, z + dt*vz
  end
end
for _ = 1, 1000000 do advance(bodies, 5, 0.01) end
print(string.format("%.9f", bodies[1].x))
