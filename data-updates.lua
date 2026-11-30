-- Remember tech costs before data-final-fixes (xyrc's tech cost scaling runs there)
CARNA_K2SO_COMPAT_COUNTS = {}
for name, tech in pairs(data.raw.technology) do
  if tech.unit and tech.unit.count then
    CARNA_K2SO_COMPAT_COUNTS[name] = tech.unit.count
  end
end
