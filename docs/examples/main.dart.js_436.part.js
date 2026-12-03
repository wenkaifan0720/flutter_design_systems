((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,F,D,A={
fY(d,e,f,g){return new A.chj(g,f,e,d,null)},
lqU(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.N;;x=t){v={}
if(x instanceof F.xk){u=x.gJM()
if(u==null){v=d.fy
if(v==null)v=B.O(B.bW(r+B.aS(d).I(0)+"#"+B.cN(d)))
v=new B.F(0,0,0+v.a,0+v.b)}else v=u.cm(w)
return v}v.a=null
v.b=0
x.dL(new A.i2i(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.O(B.bW(r+B.aS(d).I(0)+"#"+B.cN(d)))
return new B.F(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.dS){v=s.a
w=new B.t(w.a+v.a,w.b+v.b)}}},
kP7(d,e,f){var x
switch(d.a){case 0:x=C.rZ
break
case 1:x=new B.B(e,0)
break
case 2:x=new B.B(e/2,0)
break
case 3:x=f>1?new B.B(0,e/(f-1)):C.rZ
break
case 4:if(f>0){x=e/f
x=new B.B(x/2,x)}else x=C.rZ
break
case 5:if(f>0){x=e/(f+1)
x=new B.B(x,x)}else x=C.rZ
break
default:x=null}return x},
chj:function chj(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
O5:function O5(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aYp:function aYp(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.F=d
_.X=e
_.a6=f
_.ad=g
_.aj=h
_.aE=i
_.aD=j
_.T=k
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
i2j:function i2j(){},
i2i:function i2i(d){this.a=d},
i2k:function i2k(){},
i2m:function i2m(){},
i2l:function i2l(){},
i2o:function i2o(){},
i2n:function i2n(){},
hqV:function hqV(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
d01:function d01(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
bGo:function bGo(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
dul:function dul(){},
dum:function dum(){}}
B=c[0]
C=c[2]
E=c[418]
F=c[309]
D=c[334]
A=a.updateHolder(c[292],A)
A.chj.prototype={
aJ(d){var x=B.cY(d)
x=new A.aYp(C.K,D.Z,this.r,D.Z,this.x,this.y,x,C.d,0,null,null,new B.ba(),B.aW())
x.aH()
x.E(0,null)
return x},
aW(d,e){var x
y.l.a(e)
e.shO(C.K)
e.shT(D.Z)
e.snX(this.r)
e.sawI(D.Z)
e.sDA(this.x)
e.sasm(this.y)
x=B.cY(d)
e.sbR(x)
e.saxk(C.d)}}
A.O5.prototype={}
A.aYp.prototype={
shO(d){if(this.F===d)return
this.F=d
this.af()},
shT(d){if(this.X===d)return
this.X=d
this.af()},
snX(d){if(this.a6===d)return
this.a6=d
this.af()},
sawI(d){if(this.ad===d)return
this.ad=d
this.af()},
sDA(d){if(this.aj===d)return
this.aj=d
this.af()},
sasm(d){if(this.aE===d)return
this.aE=d
this.af()},
sbR(d){if(this.aD==d)return
this.aD=d
this.af()},
saxk(d){if(this.T===d)return
this.T=d
this.af()},
gah5(){switch(this.F.a){case 0:var x=this.aD===C.J
break
case 1:x=this.T===C.jm
break
default:x=null}return x},
gah4(){switch(this.F.a){case 0:var x=this.T===C.jm
break
case 1:x=this.aD===C.J
break
default:x=null}return x},
f0(d){if(!(d.b instanceof A.O5))d.b=new A.O5(null,null,C.N)},
bUX(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.F.a){case 0:x=new B.dz([o,m,n,l])
break
case 1:x=new B.dz([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.i2j()
s=x.$1(p.gah5()?v:w)
r=x.$1(p.gah5()?w:v)
q=x.$1(p.gah4()?t:u)
return new B.dz([s,r,q,x.$1(p.gah4()?u:t)])},
bvX(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof F.xk){w=x.G$
if(w==null)break
v=w.gcr()
u=C.aI.dE(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.a9.Y(x.aq).ll(t)
v=s.a
r=s.b
return new B.F(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jx)||x.G$==null)break
v=x.G$
v.toString}return new B.F(0,0,0+f.a,0+f.b)},
aLm(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.F===C.K,i=j?new B.E(0,a2.b,0,1/0):new B.E(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.bGo(B.a([],f)),d=k.a3$,a0=B.a9(k).k("as.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.bUX(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.a6
q=C.e.gb9(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.bGo(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.a6
q=C.e.gb9(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.d01(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ae$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.K)(g),++p)g[p].cm_(k.aE)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.aj-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.hqV(g,o,a2.aI(j?new B.z(n,m):new B.z(m,n)),m)},
cg(d){return this.aLm(d,this.gbvW(),new A.i2k()).c},
b5(d){var x
switch(this.F.a){case 0:x=this.aDC(new A.i2m())
break
case 1:x=this.cg(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aY(d){var x
switch(this.F.a){case 0:x=this.cg(E.bN).a
break
case 1:x=this.cg(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aU(d){var x
switch(this.F.a){case 0:x=this.cg(new B.E(0,d,0,1/0)).b
break
case 1:x=this.aDC(new A.i2l())
break
default:x=null}return x},
aX(d){var x
switch(this.F.a){case 0:x=this.cg(new B.E(0,d,0,1/0)).b
break
case 1:x=this.cg(E.bN).b
break
default:x=null}return x},
aDC(d){var x,w=this.a3$,v=B.a9(this).k("as.1"),u=0
while(w!=null){u=Math.max(u,B.eU(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ae$}return u},
iH(d){return this.u8(d)},
bF(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aLm(y.a.a(B.M.prototype.ga5.call(a5)),new A.i2n(),new A.i2o())
a5.fy=a6.c
x=a5.F===C.K
w=x?a5.gJ().a:a5.gJ().b
v=x?a5.gJ().b:a5.gJ().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.kP7(a5.ad,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.X
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.kP7(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gah5()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gah4()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.t(a2,a4):new B.t(a4,a2)
d+=a1.b}n+=l.c}},
d5(d,e){return this.i6(d,e)},
U(d,e){return this.hY(d,e)}}
A.hqV.prototype={}
A.d01.prototype={}
A.bGo.prototype={
cm_(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.dul.prototype={
aR(d){var x,w,v
this.dR(d)
x=this.a3$
for(w=y.B;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ae$}},
az(){var x,w,v
this.dQ()
x=this.a3$
for(w=y.B;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.dum.prototype={}
var z=a.updateTypes(["q(q)","F(D,E,z)"])
A.i2j.prototype={
$1(d){return Math.max(0,d)},
$S:4}
A.i2i.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:30}
A.i2k.prototype={
$2(d,e){return d.a8(C.aI,e,d.gcr())},
$S:45}
A.i2m.prototype={
$1(d){return d.a8(C.b_,1/0,d.gbe())},
$S:37}
A.i2l.prototype={
$1(d){return d.a8(C.bd,1/0,d.gbs())},
$S:37}
A.i2o.prototype={
$2(d,e){d.bB(e,!0)
return d.gJ()},
$S:45}
A.i2n.prototype={
$3(d,e,f){return A.lqU(d)},
$S:1447};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.aYp.prototype,"gbvW",0,3,null,["$3"],["bvX"],1,0,0)
w(v,"gbe","b5",0)
w(v,"gaG","aY",0)
w(v,"gbs","aU",0)
w(v,"gbj","aX",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.chj,B.ds)
v(A.O5,B.dI)
v(A.dul,B.D)
v(A.dum,A.dul)
v(A.aYp,A.dum)
u(B.cT,[A.i2j,A.i2i,A.i2m,A.i2l,A.i2n])
u(B.dr,[A.i2k,A.i2o])
u(B.W,[A.hqV,A.d01,A.bGo])
x(A.dul,B.as)
w(A.dum,B.bl)})()
B.cj(b.typeUniverse,JSON.parse('{"O5":{"dI":["D"],"dS":[],"eW":["D"],"eu":[]},"chj":{"ds":[],"aZ":[],"b":[]},"aYp":{"bl":["D","O5"],"D":[],"as":["D","O5"],"M":[],"b1":[],"as.1":"O5","bl.1":"O5","bl.0":"D","as.0":"D"}}'))
var y={a:B.I("E"),v:B.I("p<d01>"),o:B.I("p<bGo>"),h:B.I("p<q>"),b:B.I("t"),B:B.I("O5"),l:B.I("aYp")}};
(a=>{a["2VoDaFkeFCdotEsC0seXHracje8="]=a.current})($__dart_deferred_initializers__);