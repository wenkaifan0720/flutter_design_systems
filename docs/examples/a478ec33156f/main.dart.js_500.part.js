((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i2(d,e,f,g,h,i){return new A.bjL(g,d,i,h,f,e,null)},
q3d(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.G;;x=t){v={}
if(x instanceof E.Ec){u=x.gYk()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.ba(d).N(0)+"#"+B.db(d)))
v=new B.y(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.ef(new A.l58(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.ba(d).N(0)+"#"+B.db(d)))
return new B.y(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.ec){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
pfk(d,e,f){var x
switch(d.a){case 0:x=C.pC
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pC
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pC
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pC
break
default:x=null}return x},
bjL:function bjL(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
Zj:function Zj(d,e,f){this.dB$=d
this.ad$=e
this.a=f},
bxH:function bxH(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.M=d
_.Y=e
_.V=f
_.ai=g
_.ap=h
_.aH=i
_.aQ=j
_.ba=k
_.cr$=l
_.a2$=m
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
l59:function l59(){},
l58:function l58(d){this.a=d},
l5a:function l5a(){},
l5c:function l5c(){},
l5b:function l5b(){},
l5e:function l5e(){},
l5d:function l5d(){},
k46:function k46(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
e7N:function e7N(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
ctT:function ctT(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eO6:function eO6(){},
eO7:function eO7(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[327],A)
E=c[363]
D=c[403]
A.bjL.prototype={
aL(d){var x=this,w=null,v=B.dD(d),u=new B.ay(w,y.F)
u.ar(w,y.d)
u=new A.bxH(x.e,x.f,x.r,D.D,x.x,x.y,v,C.c,0,w,w,new B.b6(),u)
u.aK()
u.D(0,w)
return u},
aY(d,e){var x,w=this
y.l.a(e)
e.shw(w.e)
e.sj9(w.f)
e.spm(w.r)
e.saOC(D.D)
e.sRj(w.x)
e.saIP(w.y)
x=B.dD(d)
e.sc0(x)
e.saPm(C.c)}}
A.Zj.prototype={}
A.bxH.prototype={
shw(d){if(this.M===d)return
this.M=d
this.ae()},
sj9(d){if(this.Y===d)return
this.Y=d
this.ae()},
spm(d){if(this.V===d)return
this.V=d
this.ae()},
saOC(d){if(this.ai===d)return
this.ai=d
this.ae()},
sRj(d){if(this.ap===d)return
this.ap=d
this.ae()},
saIP(d){if(this.aH===d)return
this.aH=d
this.ae()},
sc0(d){if(this.aQ==d)return
this.aQ=d
this.ae()},
saPm(d){if(this.ba===d)return
this.ba=d
this.ae()},
gauQ(){switch(this.M.a){case 0:var x=this.aQ===C.C
break
case 1:x=this.ba===C.ip
break
default:x=null}return x},
gauP(){switch(this.M.a){case 0:var x=this.ba===C.ip
break
case 1:x=this.aQ===C.C
break
default:x=null}return x},
eB(d){if(!(d.b instanceof A.Zj))d.b=new A.Zj(null,null,C.G)},
cwJ(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.M.a){case 0:x=new B.d_([o,m,n,l])
break
case 1:x=new B.d_([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.l59()
s=x.$1(p.gauQ()?v:w)
r=x.$1(p.gauQ()?w:v)
q=x.$1(p.gauP()?t:u)
return new B.d_([s,r,q,x.$1(p.gauP()?u:t)])},
c2h(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.Ec){w=x.A$
if(w==null)break
v=w.gc3()
u=C.aE.e1(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.a5.a4(x.ak).nc(t)
v=s.a
r=s.b
return new B.y(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jT)||x.A$==null)break
v=x.A$
v.toString}return new B.y(0,0,0+f.a,0+f.b)},
b5y(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.M===C.w,i=j?new B.B(0,a2.b,0,1/0):new B.B(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.ctT(B.a([],f)),d=k.a2$,a0=B.as(k).m("aA.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cwJ(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.ctT(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.e7N(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].d5k(k.aH)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ap-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.k46(g,o,a2.aI(j?new B.D(n,m):new B.D(m,n)),m)},
c8(d){return this.b5y(d,this.gc2g(),new A.l5a()).c},
b6(d){var x
switch(this.M.a){case 0:x=this.aWz(new A.l5c())
break
case 1:x=this.c8(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
b0(d){var x
switch(this.M.a){case 0:x=this.c8(D.ce).a
break
case 1:x=this.c8(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
aU(d){var x
switch(this.M.a){case 0:x=this.c8(new B.B(0,d,0,1/0)).b
break
case 1:x=this.aWz(new A.l5b())
break
default:x=null}return x},
aZ(d){var x
switch(this.M.a){case 0:x=this.c8(new B.B(0,d,0,1/0)).b
break
case 1:x=this.c8(D.ce).b
break
default:x=null}return x},
aWz(d){var x,w=this.a2$,v=B.as(this).m("aA.1"),u=0
while(w!=null){u=Math.max(u,B.eT(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hR(d){return this.w2(d)},
bx(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.b5y(y.a.a(B.P.prototype.ga6.call(a5)),new A.l5d(),new A.l5e())
a5.fy=a6.c
x=a5.M===C.w
w=x?a5.gK().a:a5.gK().b
v=x?a5.gK().b:a5.gK().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.pfk(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.pfk(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gauQ()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gauP()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cJ(d,e){return this.hY(d,e)},
J(d,e){return this.hv(d,e)}}
A.k46.prototype={}
A.e7N.prototype={}
A.ctT.prototype={
d5k(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.eO6.prototype={
aX(d){var x,w,v
this.dO(d)
x=this.a2$
for(w=y.B;x!=null;){x.aX(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dP()
x=this.a2$
for(w=y.B;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eO7.prototype={}
var z=a.updateTypes(["q(q)","y(I,B,D)"])
A.l59.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.l58.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:35}
A.l5a.prototype={
$2(d,e){return d.Z(C.aE,e,d.gc3())},
$S:50}
A.l5c.prototype={
$1(d){return d.Z(C.aU,1/0,d.gb5())},
$S:30}
A.l5b.prototype={
$1(d){return d.Z(C.bf,1/0,d.gbf())},
$S:30}
A.l5e.prototype={
$2(d,e){d.bm(e,!0)
return d.gK()},
$S:50}
A.l5d.prototype={
$3(d,e,f){return A.q3d(d)},
$S:1784};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bxH.prototype,"gc2g",0,3,null,["$3"],["c2h"],1,0,0)
w(v,"gb5","b6",0)
w(v,"gaD","b0",0)
w(v,"gbf","aU",0)
w(v,"gbc","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bjL,B.ds)
v(A.Zj,B.dS)
v(A.eO6,B.I)
v(A.eO7,A.eO6)
v(A.bxH,A.eO7)
u(B.d6,[A.l59,A.l58,A.l5c,A.l5b,A.l5d])
u(B.dX,[A.l5a,A.l5e])
u(B.a8,[A.k46,A.e7N,A.ctT])
x(A.eO6,B.aA)
w(A.eO7,B.bk)})()
B.cw(b.typeUniverse,JSON.parse('{"bjL":{"ds":[],"aR":[],"b":[]},"Zj":{"dS":["I"],"ec":[],"fc":["I"],"eO":[]},"bxH":{"bk":["I","Zj"],"I":[],"aA":["I","Zj"],"P":[],"aU":[],"aA.1":"Zj","bk.1":"Zj","bk.0":"I","aA.0":"I"}}'))
var y={a:B.M("B"),d:B.M("cH"),v:B.M("o<e7N>"),o:B.M("o<ctT>"),h:B.M("o<q>"),F:B.M("ay<cH>"),b:B.M("p"),B:B.M("Zj"),l:B.M("bxH")}};
(a=>{a["5kPt5Ci7wquGnyPmQMc3wPNME+o="]=a.current})($__dart_deferred_initializers__);