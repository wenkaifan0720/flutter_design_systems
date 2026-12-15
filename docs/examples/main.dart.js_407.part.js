((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,A={
rr(d,e,f){var y,x,w,v,u,t,s,r,q,p,o,n,m,l,k=J.DT(e.slice(0),B.aM(e).c)
if(k.length===0||C.azi(d,k)>=f)return d
y=D.eA(d.C(1).ab())
x=new A.fTP(y,d)
w=new A.fTR(y,new A.fTQ(x,k,f))
v=w.$1(0)
u=w.$1(100)
t=v==null
if(t&&u==null){t=y.c
t===$&&B.p()
s=C.azi(x.$1(t),k)
for(r=t,q=0;q<=100;q+=0.5){p=C.azi(x.$1(q),k)
if(p>s){s=p
r=q}}return x.$1(r)}if(t){u.toString
return x.$1(u)}if(u==null)return x.$1(v)
t=y.c
t===$&&B.p()
o=t-v
n=u-t
if(o!==n)return x.$1(o<n?v:u)
m=x.$1(v)
l=x.$1(u)
return C.azi(m,k)>=C.azi(l,k)?m:l},
fTP:function fTP(d,e){this.a=d
this.b=e},
fTQ:function fTQ(d,e,f){this.a=d
this.b=e
this.c=f},
fTR:function fTR(d,e){this.a=d
this.b=e}},D,C
J=c[1]
B=c[0]
A=a.updateHolder(c[166],A)
D=c[269]
C=c[192]
var z=a.updateTypes([])
A.fTP.prototype={
$1(d){var y=this.a,x=y.a
x===$&&B.p()
y=y.b
y===$&&B.p()
y=D.eA(D.kL(x,y,d)).d
y===$&&B.p()
return B.bF(y).C(this.b.gbl())},
$S:186}
A.fTQ.prototype={
$1(d){return C.azi(this.a.$1(d),this.b)>=this.c},
$S:59}
A.fTR.prototype={
$1(d){var y,x,w,v,u,t,s,r=this.a.c
r===$&&B.p()
y=d<r?-1:1
for(x=this.b,w=r;r=d-w,r*y>0;w=v){v=Math.abs(r)<1?d:w+y
if(x.$1(v)){for(u=v,t=0;t<7;++t){s=(w+u)/2
if(x.$1(s))u=s
else w=s}return u}}return null},
$S:560};(function inheritance(){var y=a.inheritMany
y(B.da,[A.fTP,A.fTQ,A.fTR])})()};
(a=>{a["QW3Y/vYAmapYnGApRnXoaF5Sf1Q="]=a.current})($__dart_deferred_initializers__);