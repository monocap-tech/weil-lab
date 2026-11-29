"""Analytic infinite-grid gamma alias correction, nominal numerical evaluation."""
import sys,json,math
import numpy as np
h=11/3325; a=1.1; N=665
if __name__=='__main__':
    z=np.load(sys.argv[1])['trial'][:,0]; b=np.split(z,4); c=-a+h/2+np.arange(N)*h; k=h*np.array([-.5,.5]); M0=np.exp(np.array([-.5,.5])[:,None]*c)*(2*np.sinh(k/2)/(np.array([-.5,.5])*np.sqrt(h)))[:,None]
    M=[M0,M0*(-k*k/(k*k+4*np.pi**2))[:,None],M0*(2*np.pi*k/(k*k+4*np.pi**2))[:,None],M0*(1/np.tanh(k/2)-2/k)[:,None]]
    moments=sum(m@t for m,t in zip(M,b)); norm2=sum(np.dot(t,t)*d for t,d in zip(b,[1,.5,.5,1/3]))+2*np.dot(b[2],b[3])/np.pi
    for Q in [8192,16384]:
        L=Q*h; delta=2*np.prod(moments)/np.expm1(.5*L)
        bound=4*a*norm2*math.exp(-2.5*(L-2*a))/((1-math.exp(-2.5*L))*(1-math.exp(-2*(L-2*a))))
        print(json.dumps(dict(Q=Q,L=L,moments=moments.tolist(),norm2=float(norm2),leading_energy_addback=float(delta),remaining_infinite_grid_alias_bound_nominal=float(bound))))
