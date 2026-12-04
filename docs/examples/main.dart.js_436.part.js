((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,F,D,A={
fY(d,e,f,g){return new A.chs(g,f,e,d,null)},
lsh(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.N;;x=t){v={}
if(x instanceof F.xk){u=x.gJL()
if(u==null){v=d.fy
if(v==null)v=B.O(B.bW(r+B.aS(d).H(0)+"#"+B.cN(d)))
v=new B.F(0,0,0+v.a,0+v.b)}else v=u.cm(w)
return v}v.a=null
v.b=0
x.dN(new A.i3F(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.O(B.bW(r+B.aS(d).H(0)+"#"+B.cN(d)))
return new B.F(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.dR){v=s.a
w=new B.t(w.a+v.a,w.b+v.b)}}},
kQB(d,e,f){var x
switch(d.a){case 0:x=C.rW
break
case 1:x=new B.B(e,0)
break
case 2:x=new B.B(e/2,0)
break
case 3:x=f>1?new B.B(0,e/(f-1)):C.rW
break
case 4:if(f>0){x=e/f
x=new B.B(x/2,x)}else x=C.rW
break
case 5:if(f>0){x=e/(f+1)
x=new B.B(x,x)}else x=C.rW
break
default:x=null}return x},
chs:function chs(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
Ob:function Ob(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aYs:function aYs(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.F=d
_.X=e
_.a5=f
_.ad=g
_.aj=h
_.aE=i
_.aC=j
_.S=k
_.co$=l
_.a3$=m
_.bA$=n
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
i3G:function i3G(){},
i3F:function i3F(d){this.a=d},
i3H:function i3H(){},
i3J:function i3J(){},
i3I:function i3I(){},
i3L:function i3L(){},
i3K:function i3K(){},
hs3:function hs3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
d0o:function d0o(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
bGu:function bGu(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
duG:function duG(){},
duH:function duH(){}}
B=c[0]
C=c[2]
E=c[419]
F=c[310]
D=c[335]
A=a.updateHolder(c[293],A)
A.chs.prototype={
aI(d){var x=B.cZ(d)
x=new A.aYs(C.K,D.Z,this.r,D.Z,this.x,this.y,x,C.d,0,null,null,new B.bc(),B.aW())
x.aH()
x.E(0,null)
return x},
aX(d,e){var x
y.l.a(e)
e.si7(C.K)
e.shS(D.Z)
e.snV(this.r)
e.sawK(D.Z)
e.sDB(this.x)
e.saso(this.y)
x=B.cZ(d)
e.sbS(x)
e.saxm(C.d)}}
A.Ob.prototype={}
A.aYs.prototype={
si7(d){if(this.F===d)return
this.F=d
this.af()},
shS(d){if(this.X===d)return
this.X=d
this.af()},
snV(d){if(this.a5===d)return
this.a5=d
this.af()},
sawK(d){if(this.ad===d)return
this.ad=d
this.af()},
sDB(d){if(this.aj===d)return
this.aj=d
this.af()},
saso(d){if(this.aE===d)return
this.aE=d
this.af()},
sbS(d){if(this.aC==d)return
this.aC=d
this.af()},
saxm(d){if(this.S===d)return
this.S=d
this.af()},
gahb(){switch(this.F.a){case 0:var x=this.aC===C.I
break
case 1:x=this.S===C.jo
break
default:x=null}return x},
gaha(){switch(this.F.a){case 0:var x=this.S===C.jo
break
case 1:x=this.aC===C.I
break
default:x=null}return x},
f0(d){if(!(d.b instanceof A.Ob))d.b=new A.Ob(null,null,C.N)},
bVm(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.F.a){case 0:x=new B.dz([o,m,n,l])
break
case 1:x=new B.dz([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.i3G()
s=x.$1(p.gahb()?v:w)
r=x.$1(p.gahb()?w:v)
q=x.$1(p.gaha()?t:u)
return new B.dz([s,r,q,x.$1(p.gaha()?u:t)])},
bwl(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof F.xk){w=x.I$
if(w==null)break
v=w.gcv()
u=C.aJ.dE(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.aa.Y(x.ar).ll(t)
v=s.a
r=s.b
return new B.F(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jH)||x.I$==null)break
v=x.I$
v.toString}return new B.F(0,0,0+f.a,0+f.b)},
aLA(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.F===C.K,i=j?new B.E(0,a2.b,0,1/0):new B.E(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.bGu(B.a([],f)),d=k.a3$,a0=B.a9(k).k("as.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.bVm(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.a5
q=C.e.gb9(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.bGu(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.a5
q=C.e.gb9(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.d0o(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ae$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.K)(g),++p)g[p].cmo(k.aE)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.aj-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.hs3(g,o,a2.aJ(j?new B.A(n,m):new B.A(m,n)),m)},
ci(d){return this.aLA(d,this.gbwk(),new A.i3H()).c},
b5(d){var x
switch(this.F.a){case 0:x=this.aDG(new A.i3J())
break
case 1:x=this.ci(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
b_(d){var x
switch(this.F.a){case 0:x=this.ci(E.bM).a
break
case 1:x=this.ci(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aU(d){var x
switch(this.F.a){case 0:x=this.ci(new B.E(0,d,0,1/0)).b
break
case 1:x=this.aDG(new A.i3I())
break
default:x=null}return x},
aZ(d){var x
switch(this.F.a){case 0:x=this.ci(new B.E(0,d,0,1/0)).b
break
case 1:x=this.ci(E.bM).b
break
default:x=null}return x},
aDG(d){var x,w=this.a3$,v=B.a9(this).k("as.1"),u=0
while(w!=null){u=Math.max(u,B.eM(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ae$}return u},
iG(d){return this.u9(d)},
bG(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aLA(y.a.a(B.M.prototype.ga6.call(a5)),new A.i3K(),new A.i3L())
a5.fy=a6.c
x=a5.F===C.K
w=x?a5.gJ().a:a5.gJ().b
v=x?a5.gJ().b:a5.gJ().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.kQB(a5.ad,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.X
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.kQB(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gahb()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gaha()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.t(a2,a4):new B.t(a4,a2)
d+=a1.b}n+=l.c}},
da(d,e){return this.i5(d,e)},
U(d,e){return this.hX(d,e)}}
A.hs3.prototype={}
A.d0o.prototype={}
A.bGu.prototype={
cmo(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.duG.prototype={
aR(d){var x,w,v
this.dR(d)
x=this.a3$
for(w=y.B;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ae$}},
az(){var x,w,v
this.dP()
x=this.a3$
for(w=y.B;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.duH.prototype={}
var z=a.updateTypes(["q(q)","F(D,E,A)"])
A.i3G.prototype={
$1(d){return Math.max(0,d)},
$S:4}
A.i3F.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:30}
A.i3H.prototype={
$2(d,e){return d.a8(C.aJ,e,d.gcv())},
$S:45}
A.i3J.prototype={
$1(d){return d.a8(C.b_,1/0,d.gbe())},
$S:36}
A.i3I.prototype={
$1(d){return d.a8(C.bd,1/0,d.gbs())},
$S:36}
A.i3L.prototype={
$2(d,e){d.bB(e,!0)
return d.gJ()},
$S:45}
A.i3K.prototype={
$3(d,e,f){return A.lsh(d)},
$S:1447};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.aYs.prototype,"gbwk",0,3,null,["$3"],["bwl"],1,0,0)
w(v,"gbe","b5",0)
w(v,"gaG","b_",0)
w(v,"gbs","aU",0)
w(v,"gbj","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.chs,B.dr)
v(A.Ob,B.dI)
v(A.duG,B.D)
v(A.duH,A.duG)
v(A.aYs,A.duH)
u(B.cU,[A.i3G,A.i3F,A.i3J,A.i3I,A.i3K])
u(B.dq,[A.i3H,A.i3L])
u(B.X,[A.hs3,A.d0o,A.bGu])
x(A.duG,B.as)
w(A.duH,B.bl)})()
B.cl(b.typeUniverse,JSON.parse('{"Ob":{"dI":["D"],"dR":[],"eX":["D"],"ev":[]},"chs":{"dr":[],"aZ":[],"b":[]},"aYs":{"bl":["D","Ob"],"D":[],"as":["D","Ob"],"M":[],"b1":[],"as.1":"Ob","bl.1":"Ob","bl.0":"D","as.0":"D"}}'))
var y={a:B.I("E"),v:B.I("p<d0o>"),o:B.I("p<bGu>"),h:B.I("p<q>"),b:B.I("t"),B:B.I("Ob"),l:B.I("aYs")}};
(a=>{a["0IFiLPy0MlC1ynrn/jvt08peVb4="]=a.current})($__dart_deferred_initializers__);