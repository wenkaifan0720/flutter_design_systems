((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i4(d,e,f,g,h,i){return new A.bkr(g,d,i,h,f,e,null)},
qbY(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.H;;x=t){v={}
if(x instanceof E.Ej){u=x.gYz()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cs(r+B.b8(d).N(0)+"#"+B.db(d)))
v=new B.x(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.e9(new A.lbP(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cs(r+B.b8(d).N(0)+"#"+B.db(d)))
return new B.x(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.ed){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
pnl(d,e,f){var x
switch(d.a){case 0:x=C.pL
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pL
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pL
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pL
break
default:x=null}return x},
bkr:function bkr(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
ZK:function ZK(d,e,f){this.dD$=d
this.ad$=e
this.a=f},
bys:function bys(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.M=d
_.Y=e
_.V=f
_.ai=g
_.au=h
_.aI=i
_.aQ=j
_.ba=k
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
lbQ:function lbQ(){},
lbP:function lbP(d){this.a=d},
lbR:function lbR(){},
lbT:function lbT(){},
lbS:function lbS(){},
lbV:function lbV(){},
lbU:function lbU(){},
k8h:function k8h(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
e9x:function e9x(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cvk:function cvk(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
ePW:function ePW(){},
ePX:function ePX(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[327],A)
E=c[363]
D=c[403]
A.bkr.prototype={
aJ(d){var x=this,w=null,v=B.dD(d),u=new B.ax(w,y.F)
u.aq(w,y.d)
u=new A.bys(x.e,x.f,x.r,D.D,x.x,x.y,v,C.c,0,w,w,new B.b4(),u)
u.aH()
u.D(0,w)
return u},
aY(d,e){var x,w=this
y.l.a(e)
e.shy(w.e)
e.sj8(w.f)
e.spI(w.r)
e.saPk(D.D)
e.sRy(w.x)
e.saJu(w.y)
x=B.dD(d)
e.sc1(x)
e.saQ4(C.c)}}
A.ZK.prototype={}
A.bys.prototype={
shy(d){if(this.M===d)return
this.M=d
this.ae()},
sj8(d){if(this.Y===d)return
this.Y=d
this.ae()},
spI(d){if(this.V===d)return
this.V=d
this.ae()},
saPk(d){if(this.ai===d)return
this.ai=d
this.ae()},
sRy(d){if(this.au===d)return
this.au=d
this.ae()},
saJu(d){if(this.aI===d)return
this.aI=d
this.ae()},
sc1(d){if(this.aQ==d)return
this.aQ=d
this.ae()},
saQ4(d){if(this.ba===d)return
this.ba=d
this.ae()},
gavr(){switch(this.M.a){case 0:var x=this.aQ===C.B
break
case 1:x=this.ba===C.iv
break
default:x=null}return x},
gavq(){switch(this.M.a){case 0:var x=this.ba===C.iv
break
case 1:x=this.aQ===C.B
break
default:x=null}return x},
eB(d){if(!(d.b instanceof A.ZK))d.b=new A.ZK(null,null,C.H)},
cyo(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.M.a){case 0:x=new B.d1([o,m,n,l])
break
case 1:x=new B.d1([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.lbQ()
s=x.$1(p.gavr()?v:w)
r=x.$1(p.gavr()?w:v)
q=x.$1(p.gavq()?t:u)
return new B.d1([s,r,q,x.$1(p.gavq()?u:t)])},
c3M(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.Ej){w=x.A$
if(w==null)break
v=w.gc3()
u=C.aE.e1(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.a5.a4(x.ak).ng(t)
v=s.a
r=s.b
return new B.x(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jV)||x.A$==null)break
v=x.A$
v.toString}return new B.x(0,0,0+f.a,0+f.b)},
b6v(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.M===C.w,i=j?new B.B(0,a2.b,0,1/0):new B.B(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cvk(B.a([],f)),d=k.a3$,a0=B.as(k).m("aA.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cyo(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cvk(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.e9x(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].d7o(k.aI)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.au-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.k8h(g,o,a2.aK(j?new B.E(n,m):new B.E(m,n)),m)},
c8(d){return this.b6v(d,this.gc3L(),new A.lbR()).c},
b5(d){var x
switch(this.M.a){case 0:x=this.aXq(new A.lbT())
break
case 1:x=this.c8(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
b0(d){var x
switch(this.M.a){case 0:x=this.c8(D.cf).a
break
case 1:x=this.c8(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
aW(d){var x
switch(this.M.a){case 0:x=this.c8(new B.B(0,d,0,1/0)).b
break
case 1:x=this.aXq(new A.lbS())
break
default:x=null}return x},
b_(d){var x
switch(this.M.a){case 0:x=this.c8(new B.B(0,d,0,1/0)).b
break
case 1:x=this.c8(D.cf).b
break
default:x=null}return x},
aXq(d){var x,w=this.a3$,v=B.as(this).m("aA.1"),u=0
while(w!=null){u=Math.max(u,B.eX(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hR(d){return this.wd(d)},
bw(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.b6v(y.a.a(B.Q.prototype.ga6.call(a5)),new A.lbU(),new A.lbV())
a5.fy=a6.c
x=a5.M===C.w
w=x?a5.gJ().a:a5.gJ().b
v=x?a5.gJ().b:a5.gJ().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.pnl(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.pnl(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gavr()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gavq()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cI(d,e){return this.i3(d,e)},
K(d,e){return this.hx(d,e)}}
A.k8h.prototype={}
A.e9x.prototype={}
A.cvk.prototype={
d7o(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.ePW.prototype={
aZ(d){var x,w,v
this.dO(d)
x=this.a3$
for(w=y.B;x!=null;){x.aZ(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dP()
x=this.a3$
for(w=y.B;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.ePX.prototype={}
var z=a.updateTypes(["q(q)","x(I,B,E)"])
A.lbQ.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.lbP.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.lbR.prototype={
$2(d,e){return d.Z(C.aE,e,d.gc3())},
$S:50}
A.lbT.prototype={
$1(d){return d.Z(C.aU,1/0,d.gb6())},
$S:31}
A.lbS.prototype={
$1(d){return d.Z(C.bi,1/0,d.gbf())},
$S:31}
A.lbV.prototype={
$2(d,e){d.bn(e,!0)
return d.gJ()},
$S:50}
A.lbU.prototype={
$3(d,e,f){return A.qbY(d)},
$S:1810};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bys.prototype,"gc3L",0,3,null,["$3"],["c3M"],1,0,0)
w(v,"gb6","b5",0)
w(v,"gaF","b0",0)
w(v,"gbf","aW",0)
w(v,"gbd","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bkr,B.ds)
v(A.ZK,B.dT)
v(A.ePW,B.I)
v(A.ePX,A.ePW)
v(A.bys,A.ePX)
u(B.d7,[A.lbQ,A.lbP,A.lbT,A.lbS,A.lbU])
u(B.dX,[A.lbR,A.lbV])
u(B.a8,[A.k8h,A.e9x,A.cvk])
x(A.ePW,B.aA)
w(A.ePX,B.bj)})()
B.cw(b.typeUniverse,JSON.parse('{"bkr":{"ds":[],"aR":[],"b":[]},"ZK":{"dT":["I"],"ed":[],"fe":["I"],"eR":[]},"bys":{"bj":["I","ZK"],"I":[],"aA":["I","ZK"],"Q":[],"aU":[],"aA.1":"ZK","bj.1":"ZK","bj.0":"I","aA.0":"I"}}'))
var y={a:B.M("B"),d:B.M("cI"),v:B.M("o<e9x>"),o:B.M("o<cvk>"),h:B.M("o<q>"),F:B.M("ax<cI>"),b:B.M("p"),B:B.M("ZK"),l:B.M("bys")}};
(a=>{a["mbakEpozXrXD5wGs7vjWZSVXx0U="]=a.current})($__dart_deferred_initializers__);