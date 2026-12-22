((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i1(d,e,f,g,h,i){return new A.bjk(g,d,i,h,f,e,null)},
q25(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.G;;x=t){v={}
if(x instanceof E.E7){u=x.gYj()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.b8(d).N(0)+"#"+B.db(d)))
v=new B.y(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.ef(new A.l4H(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cr(r+B.b8(d).N(0)+"#"+B.db(d)))
return new B.y(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.ed){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
ped(d,e,f){var x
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
bjk:function bjk(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
Zg:function Zg(d,e,f){this.dB$=d
this.ad$=e
this.a=f},
bxe:function bxe(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
l4I:function l4I(){},
l4H:function l4H(d){this.a=d},
l4J:function l4J(){},
l4L:function l4L(){},
l4K:function l4K(){},
l4N:function l4N(){},
l4M:function l4M(){},
k3F:function k3F(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
e7t:function e7t(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cty:function cty(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eNK:function eNK(){},
eNL:function eNL(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[323],A)
E=c[358]
D=c[398]
A.bjk.prototype={
aL(d){var x=this,w=null,v=B.dD(d),u=new B.ay(w,y.F)
u.au(w,y.d)
u=new A.bxe(x.e,x.f,x.r,D.D,x.x,x.y,v,C.c,0,w,w,new B.bc(),u)
u.aK()
u.D(0,w)
return u},
aX(d,e){var x,w=this
y.l.a(e)
e.shv(w.e)
e.sj8(w.f)
e.spm(w.r)
e.saOx(D.D)
e.sRj(w.x)
e.saIK(w.y)
x=B.dD(d)
e.sc1(x)
e.saPh(C.c)}}
A.Zg.prototype={}
A.bxe.prototype={
shv(d){if(this.M===d)return
this.M=d
this.ae()},
sj8(d){if(this.Y===d)return
this.Y=d
this.ae()},
spm(d){if(this.V===d)return
this.V=d
this.ae()},
saOx(d){if(this.ai===d)return
this.ai=d
this.ae()},
sRj(d){if(this.ap===d)return
this.ap=d
this.ae()},
saIK(d){if(this.aI===d)return
this.aI=d
this.ae()},
sc1(d){if(this.aQ==d)return
this.aQ=d
this.ae()},
saPh(d){if(this.ba===d)return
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
eB(d){if(!(d.b instanceof A.Zg))d.b=new A.Zg(null,null,C.G)},
cwD(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.M.a){case 0:x=new B.d0([o,m,n,l])
break
case 1:x=new B.d0([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.l4I()
s=x.$1(p.gauO()?v:w)
r=x.$1(p.gauO()?w:v)
q=x.$1(p.gauN()?t:u)
return new B.d0([s,r,q,x.$1(p.gauN()?u:t)])},
c2e(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.E7){w=x.A$
if(w==null)break
v=w.gc3()
u=C.aE.e1(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.a5.a4(x.ak).nc(t)
v=s.a
r=s.b
return new B.y(v,r,v+u.a,r+u.b)}if(!(x instanceof B.kb)||x.A$==null)break
v=x.A$
v.toString}return new B.y(0,0,0+f.a,0+f.b)},
b5u(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.M===C.w,i=j?new B.B(0,a2.b,0,1/0):new B.B(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cty(B.a([],f)),d=k.a2$,a0=B.as(k).m("aA.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cwD(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cty(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.e7t(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].d5b(k.aI)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ap-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.k3F(g,o,a2.aJ(j?new B.E(n,m):new B.E(m,n)),m)},
ca(d){return this.b5u(d,this.gc2d(),new A.l4J()).c},
b6(d){var x
switch(this.M.a){case 0:x=this.aWu(new A.l4L())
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
aW(d){var x
switch(this.M.a){case 0:x=this.ca(new B.B(0,d,0,1/0)).b
break
case 1:x=this.aWu(new A.l4K())
break
default:x=null}return x},
b_(d){var x
switch(this.M.a){case 0:x=this.ca(new B.B(0,d,0,1/0)).b
break
case 1:x=this.ca(D.ce).b
break
default:x=null}return x},
aWu(d){var x,w=this.a2$,v=B.as(this).m("aA.1"),u=0
while(w!=null){u=Math.max(u,B.f4(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
i3(d){return this.w_(d)},
bA(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.b5u(y.a.a(B.Q.prototype.ga6.call(a5)),new A.l4M(),new A.l4N())
a5.fy=a6.c
x=a5.M===C.w
w=x?a5.gK().a:a5.gK().b
v=x?a5.gK().b:a5.gK().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.ped(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.ped(k,j,h)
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
J(d,e){return this.hu(d,e)}}
A.k3F.prototype={}
A.e7t.prototype={}
A.cty.prototype={
d5b(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.eNK.prototype={
aZ(d){var x,w,v
this.dQ(d)
x=this.a2$
for(w=y.B;x!=null;){x.aZ(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dR()
x=this.a2$
for(w=y.B;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eNL.prototype={}
var z=a.updateTypes(["q(q)","y(I,B,E)"])
A.l4I.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.l4H.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:35}
A.l4J.prototype={
$2(d,e){return d.a_(C.aE,e,d.gc3())},
$S:49}
A.l4L.prototype={
$1(d){return d.a_(C.aV,1/0,d.gb5())},
$S:31}
A.l4K.prototype={
$1(d){return d.a_(C.bh,1/0,d.gbg())},
$S:31}
A.l4N.prototype={
$2(d,e){d.bl(e,!0)
return d.gK()},
$S:49}
A.l4M.prototype={
$3(d,e,f){return A.q25(d)},
$S:1783};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bxe.prototype,"gc2d",0,3,null,["$3"],["c2e"],1,0,0)
w(v,"gb5","b6",0)
w(v,"gaF","b0",0)
w(v,"gbg","aW",0)
w(v,"gbe","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bjk,B.ds)
v(A.Zg,B.dR)
v(A.eNK,B.I)
v(A.eNL,A.eNK)
v(A.bxe,A.eNL)
u(B.d6,[A.l4I,A.l4H,A.l4L,A.l4K,A.l4M])
u(B.dY,[A.l4J,A.l4N])
u(B.a8,[A.k3F,A.e7t,A.cty])
x(A.eNK,B.aA)
w(A.eNL,B.bk)})()
B.cA(b.typeUniverse,JSON.parse('{"bjk":{"ds":[],"aS":[],"b":[]},"Zg":{"dR":["I"],"ed":[],"fc":["I"],"eO":[]},"bxe":{"bk":["I","Zg"],"I":[],"aA":["I","Zg"],"Q":[],"aX":[],"aA.1":"Zg","bk.1":"Zg","bk.0":"I","aA.0":"I"}}'))
var y={a:B.M("B"),d:B.M("cL"),v:B.M("o<e7t>"),o:B.M("o<cty>"),h:B.M("o<q>"),F:B.M("ay<cL>"),b:B.M("p"),B:B.M("Zg"),l:B.M("bxe")}};
(a=>{a["Ln3dwBkJ4wkUHIXONnyBtyGRtxE="]=a.current})($__dart_deferred_initializers__);