import P22OriginalCache
import P24VectorUniversal

namespace WeilDefect

set_option maxRecDepth 100000
set_option maxHeartbeats 0

theorem p25OriginalCacheCheck :
    nf703OriginalCache.check nf702OriginalInputs = true :=
  p22OriginalCacheCheck p24VectorUniversal

theorem p25OriginalCacheValid :
    nf703OriginalCache.Valid nf702OriginalInputs :=
  p22OriginalCacheValid p24VectorUniversal

#print axioms p25OriginalCacheCheck
#print axioms p25OriginalCacheValid

end WeilDefect
