-- ogRng <Deterministic LCG>

local M,m={},{}

M.new=function(nSeed_)
	local _dRng={seed=(nSeed_ or os.time())%2147483648}
	function _dRng:random() self.seed=(1103515245*self.seed+12345)%2147483648 return self.seed/2147483648 end
	function _dRng:range(nMin_,nMax_) return math.floor(nMin_+self:random()*((nMax_+1)-nMin_)) end
	function _dRng:float(nMin_,nMax_) return nMin_+self:random()*(nMax_-nMin_) end
	function _dRng:chance(nPct_) return self:random()<=nPct_ end
	function _dRng:pick(aArr_) return aArr_[self:range(1,#aArr_)] end
return _dRng end

return M
