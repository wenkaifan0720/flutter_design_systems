((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i9(d,e,f,g,h,i){return new A.blj(g,d,i,h,f,e,null)},
qot(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.E;;x=t){v={}
if(x instanceof E.EB){u=x.gZY()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cn(r+B.b4(d).N(0)+"#"+B.d5(d)))
v=new B.w(0,0,0+v.a,0+v.b)}else v=u.bN(w)
return v}v.a=null
v.b=0
x.e1(new A.llQ(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cn(r+B.b4(d).N(0)+"#"+B.d5(d)))
return new B.w(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e5){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
pyQ(d,e,f){var x
switch(d.a){case 0:x=C.pe
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pe
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pe
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pe
break
default:x=null}return x},
blj:function blj(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a_s:function a_s(d,e,f){this.dC$=d
this.ad$=e
this.a=f},
bzy:function bzy(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.I=d
_.Y=e
_.V=f
_.ag=g
_.aq=h
_.aK=i
_.aO=j
_.bb=k
_.cv$=l
_.a1$=m
_.bg$=n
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
llR:function llR(){},
llQ:function llQ(d){this.a=d},
llS:function llS(){},
llU:function llU(){},
llT:function llT(){},
llW:function llW(){},
llV:function llV(){},
kh_:function kh_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ed_:function ed_(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cxt:function cxt(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eU4:function eU4(){},
eU5:function eU5(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[334],A)
E=c[370]
D=c[410]
A.blj.prototype={
aI(d){var x=this,w=null,v=B.dG(d),u=new B.aw(w,y.F)
u.an(w,y.d)
u=new A.bzy(x.e,x.f,x.r,D.F,x.x,x.y,v,C.c,0,w,w,new B.b0(),u)
u.aH()
u.D(0,w)
return u},
aW(d,e){var x,w=this
y.l.a(e)
e.shD(w.e)
e.sja(w.f)
e.spW(w.r)
e.saSb(D.F)
e.sSC(w.x)
e.saMn(w.y)
x=B.dG(d)
e.sc3(x)
e.saSY(C.c)}}
A.a_s.prototype={}
A.bzy.prototype={
shD(d){if(this.I===d)return
this.I=d
this.ae()},
sja(d){if(this.Y===d)return
this.Y=d
this.ae()},
spW(d){if(this.V===d)return
this.V=d
this.ae()},
saSb(d){if(this.ag===d)return
this.ag=d
this.ae()},
sSC(d){if(this.aq===d)return
this.aq=d
this.ae()},
saMn(d){if(this.aK===d)return
this.aK=d
this.ae()},
sc3(d){if(this.aO==d)return
this.aO=d
this.ae()},
saSY(d){if(this.bb===d)return
this.bb=d
this.ae()},
gaxU(){switch(this.I.a){case 0:var x=this.aO===C.C
break
case 1:x=this.bb===C.iw
break
default:x=null}return x},
gaxT(){switch(this.I.a){case 0:var x=this.bb===C.iw
break
case 1:x=this.aO===C.C
break
default:x=null}return x},
ew(d){if(!(d.b instanceof A.a_s))d.b=new A.a_s(null,null,C.E)},
cEW(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.I.a){case 0:x=new B.d1([o,m,n,l])
break
case 1:x=new B.d1([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.llR()
s=x.$1(p.gaxU()?v:w)
r=x.$1(p.gaxU()?w:v)
q=x.$1(p.gaxT()?t:u)
return new B.d1([s,r,q,x.$1(p.gaxT()?u:t)])},
c9m(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.EB){w=x.v$
if(w==null)break
v=w.gc_()
u=C.aB.dW(w.dy,e,v)
t=y.b.a(f.b5(0,u))
s=x.a4.a5(x.aj).nt(t)
v=s.a
r=s.b
return new B.w(v,r,v+u.a,r+u.b)}if(!(x instanceof B.k4)||x.v$==null)break
v=x.v$
v.toString}return new B.w(0,0,0+f.a,0+f.b)},
bag(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.I===C.x,i=j?new B.C(0,a2.b,0,1/0):new B.C(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cxt(B.a([],f)),d=k.a1$,a0=B.ap(k).m("az.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cEW(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cxt(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.ed_(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].deR(k.aK)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.aq-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.kh_(g,o,a2.aJ(j?new B.D(n,m):new B.D(m,n)),m)},
c4(d){return this.bag(d,this.gc9l(),new A.llS()).c},
b4(d){var x
switch(this.I.a){case 0:x=this.b_L(new A.llU())
break
case 1:x=this.c4(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
b_(d){var x
switch(this.I.a){case 0:x=this.c4(D.c5).a
break
case 1:x=this.c4(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
aX(d){var x
switch(this.I.a){case 0:x=this.c4(new B.C(0,d,0,1/0)).b
break
case 1:x=this.b_L(new A.llT())
break
default:x=null}return x},
aZ(d){var x
switch(this.I.a){case 0:x=this.c4(new B.C(0,d,0,1/0)).b
break
case 1:x=this.c4(D.c5).b
break
default:x=null}return x},
b_L(d){var x,w=this.a1$,v=B.ap(this).m("az.1"),u=0
while(w!=null){u=Math.max(u,B.eR(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hC(d){return this.wH(d)},
bv(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.bag(y.a.a(B.P.prototype.ga6.call(a5)),new A.llV(),new A.llW())
a5.fy=a6.c
x=a5.I===C.x
w=x?a5.gH().a:a5.gH().b
v=x?a5.gH().b:a5.gH().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.pyQ(a5.ag,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.pyQ(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gaxU()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gaxT()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cH(d,e){return this.hR(d,e)},
K(d,e){return this.hu(d,e)}}
A.kh_.prototype={}
A.ed_.prototype={}
A.cxt.prototype={
deR(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.eU4.prototype={
aU(d){var x,w,v
this.dJ(d)
x=this.a1$
for(w=y.B;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aB(){var x,w,v
this.dK()
x=this.a1$
for(w=y.B;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eU5.prototype={}
var z=a.updateTypes(["p(p)","w(H,C,D)"])
A.llR.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.llQ.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:33}
A.llS.prototype={
$2(d,e){return d.Z(C.aB,e,d.gc_())},
$S:51}
A.llU.prototype={
$1(d){return d.Z(C.aT,1/0,d.gb6())},
$S:32}
A.llT.prototype={
$1(d){return d.Z(C.bf,1/0,d.gbf())},
$S:32}
A.llW.prototype={
$2(d,e){d.bm(e,!0)
return d.gH()},
$S:51}
A.llV.prototype={
$3(d,e,f){return A.qot(d)},
$S:1854};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bzy.prototype,"gc9l",0,3,null,["$3"],["c9m"],1,0,0)
w(v,"gb6","b4",0)
w(v,"gaE","b_",0)
w(v,"gbf","aX",0)
w(v,"gbd","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.blj,B.dr)
v(A.a_s,B.dO)
v(A.eU4,B.H)
v(A.eU5,A.eU4)
v(A.bzy,A.eU5)
u(B.d7,[A.llR,A.llQ,A.llU,A.llT,A.llV])
u(B.dR,[A.llS,A.llW])
u(B.a8,[A.kh_,A.ed_,A.cxt])
x(A.eU4,B.az)
w(A.eU5,B.bh)})()
B.cv(b.typeUniverse,JSON.parse('{"blj":{"dr":[],"aQ":[],"b":[]},"a_s":{"dO":["H"],"e5":[],"f7":["H"],"eL":[]},"bzy":{"bh":["H","a_s"],"H":[],"az":["H","a_s"],"P":[],"aR":[],"az.1":"a_s","bh.1":"a_s","bh.0":"H","az.0":"H"}}'))
var y={a:B.M("C"),d:B.M("cG"),v:B.M("o<ed_>"),o:B.M("o<cxt>"),h:B.M("o<p>"),F:B.M("aw<cG>"),b:B.M("q"),B:B.M("a_s"),l:B.M("bzy")}};
(a=>{a["ypuGX4kQ1jmhGwb8y4bfuZ7uv60="]=a.current})($__dart_deferred_initializers__);