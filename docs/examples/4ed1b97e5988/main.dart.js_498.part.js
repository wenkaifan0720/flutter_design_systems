((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i5(d,e,f,g,h,i){return new A.bkG(g,d,i,h,f,e,null)},
qe4(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.G;;x=t){v={}
if(x instanceof E.El){u=x.gYQ()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.b7(d).N(0)+"#"+B.da(d)))
v=new B.x(0,0,0+v.a,0+v.b)}else v=u.bN(w)
return v}v.a=null
v.b=0
x.e8(new A.ldD(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.b7(d).N(0)+"#"+B.da(d)))
return new B.x(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.eb){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
pph(d,e,f){var x
switch(d.a){case 0:x=C.p5
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.p5
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.p5
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.p5
break
default:x=null}return x},
bkG:function bkG(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
ZX:function ZX(d,e,f){this.dE$=d
this.ad$=e
this.a=f},
byF:function byF(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.L=d
_.Y=e
_.V=f
_.ai=g
_.au=h
_.aJ=i
_.aQ=j
_.b8=k
_.ct$=l
_.a3$=m
_.bh$=n
_.dy=o
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=p
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
ldE:function ldE(){},
ldD:function ldD(d){this.a=d},
ldF:function ldF(){},
ldH:function ldH(){},
ldG:function ldG(){},
ldJ:function ldJ(){},
ldI:function ldI(){},
k9R:function k9R(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eae:function eae(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cvB:function cvB(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eQH:function eQH(){},
eQI:function eQI(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[329],A)
E=c[365]
D=c[405]
A.bkG.prototype={
aI(d){var x=this,w=null,v=B.dD(d),u=new B.aw(w,y.F)
u.ao(w,y.d)
u=new A.byF(x.e,x.f,x.r,D.D,x.x,x.y,v,C.c,0,w,w,new B.b3(),u)
u.aH()
u.D(0,w)
return u},
aZ(d,e){var x,w=this
y.l.a(e)
e.shz(w.e)
e.sj8(w.f)
e.spJ(w.r)
e.saPV(D.D)
e.sRK(w.x)
e.saK3(w.y)
x=B.dD(d)
e.sc2(x)
e.saQF(C.c)}}
A.ZX.prototype={}
A.byF.prototype={
shz(d){if(this.L===d)return
this.L=d
this.ae()},
sj8(d){if(this.Y===d)return
this.Y=d
this.ae()},
spJ(d){if(this.V===d)return
this.V=d
this.ae()},
saPV(d){if(this.ai===d)return
this.ai=d
this.ae()},
sRK(d){if(this.au===d)return
this.au=d
this.ae()},
saK3(d){if(this.aJ===d)return
this.aJ=d
this.ae()},
sc2(d){if(this.aQ==d)return
this.aQ=d
this.ae()},
saQF(d){if(this.b8===d)return
this.b8=d
this.ae()},
gavX(){switch(this.L.a){case 0:var x=this.aQ===C.B
break
case 1:x=this.b8===C.iv
break
default:x=null}return x},
gavW(){switch(this.L.a){case 0:var x=this.b8===C.iv
break
case 1:x=this.aQ===C.B
break
default:x=null}return x},
eB(d){if(!(d.b instanceof A.ZX))d.b=new A.ZX(null,null,C.G)},
czG(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.L.a){case 0:x=new B.d1([o,m,n,l])
break
case 1:x=new B.d1([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.ldE()
s=x.$1(p.gavX()?v:w)
r=x.$1(p.gavX()?w:v)
q=x.$1(p.gavW()?t:u)
return new B.d1([s,r,q,x.$1(p.gavW()?u:t)])},
c4T(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.El){w=x.v$
if(w==null)break
v=w.gc3()
u=C.aE.e1(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.a4.a5(x.aj).nh(t)
v=s.a
r=s.b
return new B.x(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jW)||x.v$==null)break
v=x.v$
v.toString}return new B.x(0,0,0+f.a,0+f.b)},
b7a(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.L===C.w,i=j?new B.B(0,a2.b,0,1/0):new B.B(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cvB(B.a([],f)),d=k.a3$,a0=B.as(k).m("aB.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.czG(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb_(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cvB(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb_(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.eae(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].d8O(k.aJ)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.au-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.k9R(g,o,a2.aK(j?new B.D(n,m):new B.D(m,n)),m)},
c6(d){return this.b7a(d,this.gc4S(),new A.ldF()).c},
b4(d){var x
switch(this.L.a){case 0:x=this.aY3(new A.ldH())
break
case 1:x=this.c6(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
b1(d){var x
switch(this.L.a){case 0:x=this.c6(D.cf).a
break
case 1:x=this.c6(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
aV(d){var x
switch(this.L.a){case 0:x=this.c6(new B.B(0,d,0,1/0)).b
break
case 1:x=this.aY3(new A.ldG())
break
default:x=null}return x},
b0(d){var x
switch(this.L.a){case 0:x=this.c6(new B.B(0,d,0,1/0)).b
break
case 1:x=this.c6(D.cf).b
break
default:x=null}return x},
aY3(d){var x,w=this.a3$,v=B.as(this).m("aB.1"),u=0
while(w!=null){u=Math.max(u,B.eT(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hM(d){return this.wf(d)},
bx(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.b7a(y.a.a(B.P.prototype.ga6.call(a5)),new A.ldI(),new A.ldJ())
a5.fy=a6.c
x=a5.L===C.w
w=x?a5.gI().a:a5.gI().b
v=x?a5.gI().b:a5.gI().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.pph(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.pph(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gavX()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gavW()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cK(d,e){return this.i5(d,e)},
K(d,e){return this.hy(d,e)}}
A.k9R.prototype={}
A.eae.prototype={}
A.cvB.prototype={
d8O(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
for(x=l.a,w=x.length,v=d.a,u=1/0,t=1/0,s=0;s<w;++s){r=x[s]
q=l.c
p=r.c
o=q-p
switch(v){case 0:n=0
break
case 1:n=o
break
case 2:n=o/2
break
default:n=null}r.f=n
m=r.d.a
u=Math.min(u,n+m[2])
t=Math.min(t,q-n-p+m[3])}l.d=isFinite(u)?u:0
l.e=isFinite(t)?t:0}}
A.eQH.prototype={
aY(d){var x,w,v
this.dN(d)
x=this.a3$
for(w=y.B;x!=null;){x.aY(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dO()
x=this.a3$
for(w=y.B;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eQI.prototype={}
var z=a.updateTypes(["p(p)","x(H,B,D)"])
A.ldE.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.ldD.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.ldF.prototype={
$2(d,e){return d.Z(C.aE,e,d.gc3())},
$S:51}
A.ldH.prototype={
$1(d){return d.Z(C.aU,1/0,d.gb6())},
$S:32}
A.ldG.prototype={
$1(d){return d.Z(C.bf,1/0,d.gbf())},
$S:32}
A.ldJ.prototype={
$2(d,e){d.bm(e,!0)
return d.gI()},
$S:51}
A.ldI.prototype={
$3(d,e,f){return A.qe4(d)},
$S:1822};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.byF.prototype,"gc4S",0,3,null,["$3"],["c4T"],1,0,0)
w(v,"gb6","b4",0)
w(v,"gaF","b1",0)
w(v,"gbf","aV",0)
w(v,"gbd","b0",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bkG,B.dt)
v(A.ZX,B.dT)
v(A.eQH,B.H)
v(A.eQI,A.eQH)
v(A.byF,A.eQI)
u(B.d6,[A.ldE,A.ldD,A.ldH,A.ldG,A.ldI])
u(B.dU,[A.ldF,A.ldJ])
u(B.a8,[A.k9R,A.eae,A.cvB])
x(A.eQH,B.aB)
w(A.eQI,B.bj)})()
B.cv(b.typeUniverse,JSON.parse('{"bkG":{"dt":[],"aR":[],"b":[]},"ZX":{"dT":["H"],"eb":[],"ff":["H"],"eQ":[]},"byF":{"bj":["H","ZX"],"H":[],"aB":["H","ZX"],"P":[],"aU":[],"aB.1":"ZX","bj.1":"ZX","bj.0":"H","aB.0":"H"}}'))
var y={a:B.M("B"),d:B.M("cG"),v:B.M("o<eae>"),o:B.M("o<cvB>"),h:B.M("o<p>"),F:B.M("aw<cG>"),b:B.M("q"),B:B.M("ZX"),l:B.M("byF")}};
(a=>{a["CIxO2b0TAx+fKzhiMirSybcV9Uk="]=a.current})($__dart_deferred_initializers__);