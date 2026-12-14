((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,F,A={
xS(d,e,f,g,h,i,j,k,l,m,n,o,p,q){return new A.Ya(p,e,n,m,h,g,q,o,k,i,l,f,!1,j,null)},
nCn(d){return Math.max(0,d.b)},
hf:function hf(d,e){this.a=d
this.b=e},
uZ:function uZ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lj:function lj(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
Ya:function Ya(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.z=l
_.Q=m
_.as=n
_.at=o
_.ax=p
_.ay=q
_.a=r},
bZW:function bZW(d,e,f,g,h,i,j,k,l,m){var _=this
_.d=$
_.e=d
_.r=_.f=null
_.RE$=e
_.RF$=f
_.yo$=g
_.a_B$=h
_.w2$=i
_.a_C$=j
_.M3$=k
_.cp$=l
_.am$=m
_.c=_.a=null},
jlh:function jlh(d){this.a=d},
jlg:function jlg(){},
jlj:function jlj(){},
jli:function jli(d,e,f){this.a=d
this.b=e
this.c=f},
jlf:function jlf(){},
jln:function jln(d){this.a=d},
jlk:function jlk(d,e){this.a=d
this.b=e},
jll:function jll(d,e){this.a=d
this.b=e},
jlm:function jlm(d){this.a=d},
cdb:function cdb(){},
e7Z:function e7Z(){}},D,G,E,H,I
C=c[0]
B=c[2]
F=c[343]
A=a.updateHolder(c[211],A)
D=c[328]
G=c[341]
E=c[363]
H=c[346]
I=c[618]
A.hf.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.hf&&e.a===this.a&&e.b===this.b},
ga9(d){return C.aI(this.a,this.b,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){return"RawPieSlice("+this.a+", "+C.aA(this.b)+")"}}
A.uZ.prototype={}
A.lj.prototype={}
A.Ya.prototype={
p(){var x=null
return new A.bZW(E.hZ,x,!1,!1,!1,x,!1,$,x,x)},
d8(d,e){return this.d.$2(d,e)}}
A.bZW.prototype={
gKz(){var x,w=this,v=w.d
if(v===$){x=C.hK(null,1,w)
x.e8()
x.f1$.E(0,new A.jlh(w))
w.d!==$&&C.aJ()
w.d=x
v=x}return v},
ga24(){return this.a.at},
gacP(){return this.f!=null},
Lo(){return this.Aj(null,null)},
aJ(){this.aN()
this.azZ()},
an(d){var x,w,v,u,t=this
t.ar(d)
t.aDn(d.at)
if(C.bu(d.c,t.a.c))return
x=t.gKz()
w=x.x
w===$&&C.p()
t.e=t.Uz(w,d)
x.st(0)
w=t.c
w.toString
w=D.bP(w)
v=t.a.ay
if(v==null)v=new D.ce(1,400)
D.fP(x,1,new D.li(w).yO(v),I.bu,null)
u=t.f
if(u!=null&&!t.bUz(u)){t.f=null
t.sJJ(null)
t.yo$=!1
x=t.a.z
if(x!=null)x.$1(null)}},
m(){this.gKz().m()
this.ayh()
this.br3()},
bUz(d){var x
if(d>=0){x=this.a.c
x=d<x.length&&Math.max(0,x[d].b)>0}else x=!1
return x},
Uz(d,e){var x,w,v,u,t=C.a([],y.l)
for(x=e.c,w=d>=1,v=0;v<x.length;++v){if(w)u=Math.max(0,x[v].b)
else{u=this.e
u=v<u.length?u[v]:0
u=C.bk(u,Math.max(0,x[v].b),d)
u.toString}t.push(u)}return t},
auU(d,e){var x=null,w=this.a.w
w=w==null?x:w.$1(d)
if(w==null){w=this.a.x
w=w==null?x:w.cS(d,e)}return w==null?D.bp(d,D.b6(e.gap()),x,x):w},
a8g(d,e){var x=B.d.aL(this.a.c,0,new A.jlj()),w=this.a.c[d],v=x===0?0:Math.max(0,w.b)/x
return e.Zc(D.k8(v,D.b6(e.gap()),0),w.a,this.auU(Math.max(0,w.b),e))},
Ya(d){var x,w,v=this,u=v.a,t=u.y
if(t!=null)return t
x=C.a([d.awn(u.c.length)],y.k)
u=v.a.c
if(u.length!==0){w=new C.b5(u,A.nYE(),C.aO(u).l("b5<1,r>"))
x.push(d.QB(v.auU(w.bT(0,H.d_),d),v.auU(w.bT(0,E.aZ),d)))}return B.d.aF(x,d.glH())},
wC(d,e,f){var x,w=this,v=d==null
if(v)w.yo$=!1
x=d==w.f
if(x&&e==w.w2$)return
w.n(new A.jli(w,d,e))
if(x)return
x=w.a.z
if(x!=null)x.$1(d)
if(f&&!v){v=w.c
v.toString
D.CT(v,w.a8g(d,D.S(v)))}},
Aj(d,e){return this.wC(d,e,!1)},
c9M(d){var x,w,v,u,t,s,r,q,p,o=this.r
if(o==null)return null
x=d.bd(0,o.b)
w=x.gh4()
if(w>o.c||w<o.d)return null
v=Math.atan2(x.a,-x.b)
if(v<0)v+=6.283185307179586
if(this.c.q(y.o).w===B.E)v=B.i.a5(6.283185307179586-v,6.283185307179586)
for(u=o.e,t=u.length,s=0,r=0;r<t;++r,s=p){q=u[r].c
p=s+q*2*3.141592653589793
if(q>0&&v>=s&&v<p)return r}return null},
Gi(d,e){var x,w=d+e,v=this.a
for(;;){x=w>=0
if(!(x&&w<v.c.length))break
if(x){x=v.c
x=w<x.length&&Math.max(0,x[w].b)>0}else x=!1
if(x)return w
w+=e}return null},
WG(d){var x,w,v,u=this,t=u.c.q(y.o).w,s=u.f,r=u.a.c.length
if(d.i(0,B.hs)){if(s==null)return B.ax
u.Aj(null,null)
return B.b6}else if(d.i(0,B.cN)||d.i(0,B.d1)||d.i(0,B.cn)||d.i(0,B.bL)){if(!d.i(0,B.bL))x=d.i(0,B.cN)!==(t===B.E)&&!d.i(0,B.cn)
else x=!0
w=x?1:-1
if(s==null)v=u.Gi(w>0?-1:r,w)
else{t=u.Gi(s,w)
v=t==null?s:t}}else if(d.i(0,B.dA))v=u.Gi(-1,1)
else if(d.i(0,B.dB))v=u.Gi(r,-1)
else return B.ax
if(v!=null)u.wC(v,null,!0)
return B.b6},
bzc(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.c.q(y.o).w,k=l===B.E,j=m.a.f.Y(l).nS(new C.F(0,0,0+d.a,0+d.b)),i=Math.max(0,Math.min(j.c-j.a,j.d-j.b)/2),h=m.gKz().x
h===$&&C.p()
x=m.a
x.toString
w=m.Uz(h,x)
v=B.d.aL(w,0,new A.jlf())
u=C.a([],y.h)
for(h=v===0,t=0,s=0;s<w.length;++s){r=h?0:w[s]/v
q=k?-1:1
u.push(new A.uZ(m.a.c[s].a,w[s],r,-1.5707963267948966+q*t*2*3.141592653589793,q*r*2*3.141592653589793))
t+=r}p=m.f
if(p==null)o=null
else{h=u[p]
o=h.d+h.e/2}h=j.gb9()
x=m.a.r
n=o==null?null:j.gb9().au(0,new C.q(Math.cos(o),Math.sin(o)).bo(0,i))
return new A.lj(d,h,i,i*x,u,p,n,m.w2$,m.gaBV())},
h(d){var x,w,v,u,t,s,r=this,q=null,p=D.S(d),o=r.f,n=r.a.c.length,m=o==null,l=m?r.Gi(-1,1):r.Gi(o,1),k=m?r.Gi(n,-1):r.Gi(o,-1),j=r.a.e
m=m?r.Ya(p):r.a8g(o,p)
r.a.toString
x=l==null
w=x?q:new A.jlk(r,l)
v=k==null
u=v?q:new A.jll(r,k)
x=x?q:r.a8g(l,p)
v=v?q:r.a8g(k,p)
t=r.a
s=t.as
return r.beG(!1,new F.a6(new A.jlm(r),q),t.Q,j,x,r.gWF(),w,u,s,new A.jln(r),v,m)}}
A.cdb.prototype={
m(){var x=this,w=x.am$
if(w!=null)w.a2(x.gd1())
x.am$=null
x.R()},
bG(){this.bR()
this.bS()
this.d2()}}
A.e7Z.prototype={}
var z=a.updateTypes(["eT(aR)","r(r,hf)","r(hf)"])
A.jlh.prototype={
$0(){return this.a.n(new A.jlg())},
$S:0}
A.jlg.prototype={
$0(){},
$S:0}
A.jlj.prototype={
$2(d,e){return d+Math.max(0,e.b)},
$S:z+1}
A.jli.prototype={
$0(){var x=this.a,w=this.b
x.f=w
x.sJJ(w==null?null:this.c)},
$S:0}
A.jlf.prototype={
$2(d,e){return d+e},
$S:15}
A.jln.prototype={
$2(d,e){var x=this.a
return x.Aj(x.c9M(d),e)},
$S:388}
A.jlk.prototype={
$0(){return this.a.wC(this.b,null,!0)},
$S:0}
A.jll.prototype={
$0(){return this.a.wC(this.b,null,!0)},
$S:0}
A.jlm.prototype={
$2(d,e){var x,w,v,u=e.b
u=isFinite(u)?u:300
x=e.d
x=isFinite(x)?x:u
w=this.a
v=w.r=w.bzc(new C.A(u,x))
return G.e_(w.a.d8(d,v),v.a)},
$S:40};(function aliases(){var x=A.cdb.prototype
x.br3=x.m})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(A,"nYE","nCn",2)
w(A.bZW.prototype,"gWF","WG",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(C.a8,[A.hf,A.uZ,A.lj])
u(A.Ya,C.k)
u(A.cdb,C.m)
u(A.e7Z,A.cdb)
u(A.bZW,A.e7Z)
v(C.dR,[A.jlh,A.jlg,A.jli,A.jlk,A.jll])
v(C.dX,[A.jlj,A.jlf,A.jln,A.jlm])
x(A.cdb,C.dv)
w(A.e7Z,D.aOR)})()
C.cy(b.typeUniverse,JSON.parse('{"Ya":{"k":[],"b":[]},"bZW":{"m":["Ya"]}}'))
var y={o:C.L("e3"),h:C.L("o<uZ>"),k:C.L("o<l>"),l:C.L("o<r>")}};
(a=>{a["oPGITggHyn+Ch9FIlqHi/1YEEH8="]=a.current})($__dart_deferred_initializers__);