((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i4(d,e,f,g,h,i){return new A.bkC(g,d,i,h,f,e,null)},
qcN(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.H;;x=t){v={}
if(x instanceof E.Ei){u=x.gYB()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.b8(d).N(0)+"#"+B.db(d)))
v=new B.x(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.e7(new A.lct(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.b8(d).N(0)+"#"+B.db(d)))
return new B.x(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.ec){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
po4(d,e,f){var x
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
bkC:function bkC(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
ZQ:function ZQ(d,e,f){this.dD$=d
this.ad$=e
this.a=f},
byA:function byA(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.L=d
_.Y=e
_.V=f
_.ai=g
_.au=h
_.aJ=i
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
lcu:function lcu(){},
lct:function lct(d){this.a=d},
lcv:function lcv(){},
lcx:function lcx(){},
lcw:function lcw(){},
lcz:function lcz(){},
lcy:function lcy(){},
k8V:function k8V(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
e9O:function e9O(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cvs:function cvs(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eQd:function eQd(){},
eQe:function eQe(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[329],A)
E=c[365]
D=c[405]
A.bkC.prototype={
aI(d){var x=this,w=null,v=B.dD(d),u=new B.ax(w,y.F)
u.aq(w,y.d)
u=new A.byA(x.e,x.f,x.r,D.D,x.x,x.y,v,C.c,0,w,w,new B.b4(),u)
u.aH()
u.D(0,w)
return u},
aZ(d,e){var x,w=this
y.l.a(e)
e.shy(w.e)
e.sj8(w.f)
e.spI(w.r)
e.saPp(D.D)
e.sRA(w.x)
e.saJz(w.y)
x=B.dD(d)
e.sc1(x)
e.saQ9(C.c)}}
A.ZQ.prototype={}
A.byA.prototype={
shy(d){if(this.L===d)return
this.L=d
this.ae()},
sj8(d){if(this.Y===d)return
this.Y=d
this.ae()},
spI(d){if(this.V===d)return
this.V=d
this.ae()},
saPp(d){if(this.ai===d)return
this.ai=d
this.ae()},
sRA(d){if(this.au===d)return
this.au=d
this.ae()},
saJz(d){if(this.aJ===d)return
this.aJ=d
this.ae()},
sc1(d){if(this.aQ==d)return
this.aQ=d
this.ae()},
saQ9(d){if(this.ba===d)return
this.ba=d
this.ae()},
gavy(){switch(this.L.a){case 0:var x=this.aQ===C.B
break
case 1:x=this.ba===C.iv
break
default:x=null}return x},
gavx(){switch(this.L.a){case 0:var x=this.ba===C.iv
break
case 1:x=this.aQ===C.B
break
default:x=null}return x},
eB(d){if(!(d.b instanceof A.ZQ))d.b=new A.ZQ(null,null,C.H)},
cyG(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.L.a){case 0:x=new B.d1([o,m,n,l])
break
case 1:x=new B.d1([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.lcu()
s=x.$1(p.gavy()?v:w)
r=x.$1(p.gavy()?w:v)
q=x.$1(p.gavx()?t:u)
return new B.d1([s,r,q,x.$1(p.gavx()?u:t)])},
c40(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.Ei){w=x.A$
if(w==null)break
v=w.gc2()
u=C.aE.e1(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.a5.a4(x.ak).ng(t)
v=s.a
r=s.b
return new B.x(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jW)||x.A$==null)break
v=x.A$
v.toString}return new B.x(0,0,0+f.a,0+f.b)},
b6B(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.L===C.w,i=j?new B.B(0,a2.b,0,1/0):new B.B(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cvs(B.a([],f)),d=k.a3$,a0=B.as(k).m("aA.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cyG(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cvs(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.e9O(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].d7G(k.aJ)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.au-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.k8V(g,o,a2.aK(j?new B.E(n,m):new B.E(m,n)),m)},
c5(d){return this.b6B(d,this.gc4_(),new A.lcv()).c},
b4(d){var x
switch(this.L.a){case 0:x=this.aXu(new A.lcx())
break
case 1:x=this.c5(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
b0(d){var x
switch(this.L.a){case 0:x=this.c5(D.cf).a
break
case 1:x=this.c5(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
aU(d){var x
switch(this.L.a){case 0:x=this.c5(new B.B(0,d,0,1/0)).b
break
case 1:x=this.aXu(new A.lcw())
break
default:x=null}return x},
b_(d){var x
switch(this.L.a){case 0:x=this.c5(new B.B(0,d,0,1/0)).b
break
case 1:x=this.c5(D.cf).b
break
default:x=null}return x},
aXu(d){var x,w=this.a3$,v=B.as(this).m("aA.1"),u=0
while(w!=null){u=Math.max(u,B.eW(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hM(d){return this.wg(d)},
bw(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.b6B(y.a.a(B.P.prototype.ga6.call(a5)),new A.lcy(),new A.lcz())
a5.fy=a6.c
x=a5.L===C.w
w=x?a5.gI().a:a5.gI().b
v=x?a5.gI().b:a5.gI().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.po4(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.po4(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gavy()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gavx()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cH(d,e){return this.i5(d,e)},
K(d,e){return this.hx(d,e)}}
A.k8V.prototype={}
A.e9O.prototype={}
A.cvs.prototype={
d7G(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.eQd.prototype={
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
A.eQe.prototype={}
var z=a.updateTypes(["q(q)","x(H,B,E)"])
A.lcu.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.lct.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.lcv.prototype={
$2(d,e){return d.Z(C.aE,e,d.gc2())},
$S:51}
A.lcx.prototype={
$1(d){return d.Z(C.aU,1/0,d.gb6())},
$S:32}
A.lcw.prototype={
$1(d){return d.Z(C.bf,1/0,d.gbf())},
$S:32}
A.lcz.prototype={
$2(d,e){d.bn(e,!0)
return d.gI()},
$S:51}
A.lcy.prototype={
$3(d,e,f){return A.qcN(d)},
$S:1816};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.byA.prototype,"gc4_",0,3,null,["$3"],["c40"],1,0,0)
w(v,"gb6","b4",0)
w(v,"gaF","b0",0)
w(v,"gbf","aU",0)
w(v,"gbc","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bkC,B.dt)
v(A.ZQ,B.dT)
v(A.eQd,B.H)
v(A.eQe,A.eQd)
v(A.byA,A.eQe)
u(B.d6,[A.lcu,A.lct,A.lcx,A.lcw,A.lcy])
u(B.dU,[A.lcv,A.lcz])
u(B.a8,[A.k8V,A.e9O,A.cvs])
x(A.eQd,B.aA)
w(A.eQe,B.bj)})()
B.cv(b.typeUniverse,JSON.parse('{"bkC":{"dt":[],"aR":[],"b":[]},"ZQ":{"dT":["H"],"ec":[],"ff":["H"],"eQ":[]},"byA":{"bj":["H","ZQ"],"H":[],"aA":["H","ZQ"],"P":[],"aU":[],"aA.1":"ZQ","bj.1":"ZQ","bj.0":"H","aA.0":"H"}}'))
var y={a:B.M("B"),d:B.M("cG"),v:B.M("o<e9O>"),o:B.M("o<cvs>"),h:B.M("o<q>"),F:B.M("ax<cG>"),b:B.M("p"),B:B.M("ZQ"),l:B.M("byA")}};
(a=>{a["PNIMczRFjSWHKKd53pxCqMEEIVk="]=a.current})($__dart_deferred_initializers__);