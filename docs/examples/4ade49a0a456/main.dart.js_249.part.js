((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,D,E,A={
tru(d,e,f){var x,w,v,u,t,s=Math.max(1,f),r=e-d,q=isFinite(r)?r/s:e/s-d/s
if(q<=0)return r
x=D.i.ce(Math.log(q)/2.302585092994046)
w=Math.pow(10,x)
v=q/w
if(v>=7.071)u=10
else if(v>=3.162)u=5
else{t=v>=1.414?2:1
u=t}return C.cyQ(u*w,Math.max(0,-x))},
eLL:function eLL(){},
Dl:function Dl(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h},
ajt(d){var x,w,v
if(!isFinite(d))return 0
for(x=0;x<10;++x){w=d*C.tmj(x)
v=Math.abs(w)*1e-15
v=v>1e-7?v:1e-7
if(Math.abs(w-D.i.cP(w))<v)return x}return 10}},C
B=c[0]
D=c[2]
E=c[461]
A=a.updateHolder(c[377],A)
C=c[454]
A.eLL.prototype={}
A.Dl.prototype={
d7(d,e){var x,w,v=this,u=v.d,t=v.c
if(u===t)return(v.a+v.b)/2
x=u-t
if(isFinite(x))w=(e-t)/x
else{t/=2
w=(e/2-t)/(u/2-t)}u=v.a
return u+w*(v.b-u)},
N8(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return B.a([new E.eY(p,r.d7(0,p),C.aL(p,C.az(d.gab()),null,null),A.ajt(p))],y.d)
x=A.tru(p,q,e)
w=A.ajt(x)
v=D.i.cB(p/x-1e-9)
u=D.i.ce(q/x+1e-9)
q=B.a([],y.d)
for(p=x<1e-9,t=v;t<=u;++t){s=t*x
s=p?s:C.cyQ(s,A.ajt(x))
q.push(new E.eY(s,r.d7(0,s),C.aL(s,C.az(d.gab()),w,null),w))}return q},
jT(d){return this.N8(d,5)},
Y(d){var x=this
return"RawLinearScale("+B.aS(x.c)+"\u2013"+B.aS(x.d)+" \u2192 "+B.aS(x.a)+"\u2013"+B.aS(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(A.eLL,B.ah)
x(A.Dl,A.eLL)})()
var y={d:B.O("n<eY>")}};
(a=>{a["hwQr7aPLctkWhmKbbDMsV+J4BBA="]=a.current})($__dart_deferred_initializers__);