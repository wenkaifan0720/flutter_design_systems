((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i1(d,e,f,g,h,i){return new A.bje(g,d,i,h,f,e,null)},
q1D(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.G;;x=t){v={}
if(x instanceof E.E7){u=x.gYk()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.b8(d).N(0)+"#"+B.db(d)))
v=new B.y(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.ef(new A.l4m(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.b8(d).N(0)+"#"+B.db(d)))
return new B.y(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.ed){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
pdN(d,e,f){var x
switch(d.a){case 0:x=C.pB
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pB
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pB
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pB
break
default:x=null}return x},
bje:function bje(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
Zf:function Zf(d,e,f){this.dB$=d
this.ad$=e
this.a=f},
bx8:function bx8(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.M=d
_.Y=e
_.V=f
_.ai=g
_.ap=h
_.aI=i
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
l4n:function l4n(){},
l4m:function l4m(d){this.a=d},
l4o:function l4o(){},
l4q:function l4q(){},
l4p:function l4p(){},
l4s:function l4s(){},
l4r:function l4r(){},
k3k:function k3k(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
e7n:function e7n(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
ctt:function ctt(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eND:function eND(){},
eNE:function eNE(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[323],A)
E=c[358]
D=c[398]
A.bje.prototype={
aL(d){var x=this,w=null,v=B.dD(d),u=new B.az(w,y.F)
u.au(w,y.d)
u=new A.bx8(x.e,x.f,x.r,D.D,x.x,x.y,v,C.c,0,w,w,new B.bc(),u)
u.aK()
u.D(0,w)
return u},
aY(d,e){var x,w=this
y.l.a(e)
e.shu(w.e)
e.sj8(w.f)
e.spl(w.r)
e.saOv(D.D)
e.sRi(w.x)
e.saII(w.y)
x=B.dD(d)
e.sc1(x)
e.saPf(C.c)}}
A.Zf.prototype={}
A.bx8.prototype={
shu(d){if(this.M===d)return
this.M=d
this.ae()},
sj8(d){if(this.Y===d)return
this.Y=d
this.ae()},
spl(d){if(this.V===d)return
this.V=d
this.ae()},
saOv(d){if(this.ai===d)return
this.ai=d
this.ae()},
sRi(d){if(this.ap===d)return
this.ap=d
this.ae()},
saII(d){if(this.aI===d)return
this.aI=d
this.ae()},
sc1(d){if(this.aQ==d)return
this.aQ=d
this.ae()},
saPf(d){if(this.ba===d)return
this.ba=d
this.ae()},
gauO(){switch(this.M.a){case 0:var x=this.aQ===C.C
break
case 1:x=this.ba===C.ip
break
default:x=null}return x},
gauN(){switch(this.M.a){case 0:var x=this.ba===C.ip
break
case 1:x=this.aQ===C.C
break
default:x=null}return x},
eB(d){if(!(d.b instanceof A.Zf))d.b=new A.Zf(null,null,C.G)},
cwr(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.M.a){case 0:x=new B.d0([o,m,n,l])
break
case 1:x=new B.d0([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.l4n()
s=x.$1(p.gauO()?v:w)
r=x.$1(p.gauO()?w:v)
q=x.$1(p.gauN()?t:u)
return new B.d0([s,r,q,x.$1(p.gauN()?u:t)])},
c23(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.E7){w=x.A$
if(w==null)break
v=w.gc3()
u=C.aE.e1(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.a5.a4(x.ak).nb(t)
v=s.a
r=s.b
return new B.y(v,r,v+u.a,r+u.b)}if(!(x instanceof B.kb)||x.A$==null)break
v=x.A$
v.toString}return new B.y(0,0,0+f.a,0+f.b)},
b5r(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.M===C.w,i=j?new B.B(0,a2.b,0,1/0):new B.B(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.ctt(B.a([],f)),d=k.a2$,a0=B.as(k).m("aA.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cwr(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.ctt(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.e7n(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].d50(k.aI)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ap-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.k3k(g,o,a2.aJ(j?new B.E(n,m):new B.E(m,n)),m)},
ca(d){return this.b5r(d,this.gc22(),new A.l4o()).c},
b6(d){var x
switch(this.M.a){case 0:x=this.aWq(new A.l4q())
break
case 1:x=this.ca(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
b0(d){var x
switch(this.M.a){case 0:x=this.ca(D.ce).a
break
case 1:x=this.ca(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
aV(d){var x
switch(this.M.a){case 0:x=this.ca(new B.B(0,d,0,1/0)).b
break
case 1:x=this.aWq(new A.l4p())
break
default:x=null}return x},
b_(d){var x
switch(this.M.a){case 0:x=this.ca(new B.B(0,d,0,1/0)).b
break
case 1:x=this.ca(D.ce).b
break
default:x=null}return x},
aWq(d){var x,w=this.a2$,v=B.as(this).m("aA.1"),u=0
while(w!=null){u=Math.max(u,B.f4(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
i3(d){return this.w_(d)},
bA(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.b5r(y.a.a(B.Q.prototype.ga6.call(a5)),new A.l4r(),new A.l4s())
a5.fy=a6.c
x=a5.M===C.w
w=x?a5.gK().a:a5.gK().b
v=x?a5.gK().b:a5.gK().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.pdN(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.pdN(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gauO()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gauN()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cP(d,e){return this.hX(d,e)},
J(d,e){return this.ht(d,e)}}
A.k3k.prototype={}
A.e7n.prototype={}
A.ctt.prototype={
d50(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.eND.prototype={
aZ(d){var x,w,v
this.dP(d)
x=this.a2$
for(w=y.B;x!=null;){x.aZ(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dQ()
x=this.a2$
for(w=y.B;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eNE.prototype={}
var z=a.updateTypes(["q(q)","y(I,B,E)"])
A.l4n.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.l4m.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:35}
A.l4o.prototype={
$2(d,e){return d.a_(C.aE,e,d.gc3())},
$S:50}
A.l4q.prototype={
$1(d){return d.a_(C.aV,1/0,d.gb5())},
$S:31}
A.l4p.prototype={
$1(d){return d.a_(C.bh,1/0,d.gbg())},
$S:31}
A.l4s.prototype={
$2(d,e){d.bl(e,!0)
return d.gK()},
$S:50}
A.l4r.prototype={
$3(d,e,f){return A.q1D(d)},
$S:1782};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bx8.prototype,"gc22",0,3,null,["$3"],["c23"],1,0,0)
w(v,"gb5","b6",0)
w(v,"gaF","b0",0)
w(v,"gbg","aV",0)
w(v,"gbe","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bje,B.ds)
v(A.Zf,B.dR)
v(A.eND,B.I)
v(A.eNE,A.eND)
v(A.bx8,A.eNE)
u(B.d6,[A.l4n,A.l4m,A.l4q,A.l4p,A.l4r])
u(B.dY,[A.l4o,A.l4s])
u(B.a8,[A.k3k,A.e7n,A.ctt])
x(A.eND,B.aA)
w(A.eNE,B.bk)})()
B.cA(b.typeUniverse,JSON.parse('{"bje":{"ds":[],"aS":[],"b":[]},"Zf":{"dR":["I"],"ed":[],"fc":["I"],"eO":[]},"bx8":{"bk":["I","Zf"],"I":[],"aA":["I","Zf"],"Q":[],"aX":[],"aA.1":"Zf","bk.1":"Zf","bk.0":"I","aA.0":"I"}}'))
var y={a:B.M("B"),d:B.M("cL"),v:B.M("o<e7n>"),o:B.M("o<ctt>"),h:B.M("o<q>"),F:B.M("az<cL>"),b:B.M("p"),B:B.M("Zf"),l:B.M("bx8")}};
(a=>{a["fEL07PPLCWOScizPSMSE8p8aKIA="]=a.current})($__dart_deferred_initializers__);