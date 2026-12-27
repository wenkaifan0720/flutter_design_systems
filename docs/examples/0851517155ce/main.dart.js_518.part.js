((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
i8(d,e,f,g,h,i){return new A.bBB(g,d,i,h,f,e,null)},
teV(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.H;;x=t){v={}
if(x instanceof E.Hp){u=x.ga2o()
if(u==null){v=d.fy
if(v==null)v=B.P(B.co(r+B.ba(d).S(0)+"#"+B.d8(d)))
v=new B.x(0,0,0+v.a,0+v.b)}else v=u.bN(w)
return v}v.a=null
v.b=0
x.e5(new A.mGo(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.P(B.co(r+B.ba(d).S(0)+"#"+B.d8(d)))
return new B.x(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e6){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
rlp(d,e,f){var x
switch(d.a){case 0:x=C.qC
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.qC
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.qC
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.qC
break
default:x=null}return x},
bBB:function bBB(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a46:function a46(d,e,f){this.dP$=d
this.af$=e
this.a=f},
bSi:function bSi(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.M=d
_.Y=e
_.W=f
_.ag=g
_.ap=h
_.aF=i
_.aE=j
_.aW=k
_.cF$=l
_.a4$=m
_.bn$=n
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
mGp:function mGp(){},
mGo:function mGo(d){this.a=d},
mGq:function mGq(){},
mGs:function mGs(){},
mGr:function mGr(){},
mGu:function mGu(){},
mGt:function mGt(){},
loV:function loV(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eKY:function eKY(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cXi:function cXi(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
fuC:function fuC(){},
fuD:function fuD(){}},D
B=c[0]
C=c[2]
E=c[412]
A=a.updateHolder(c[371],A)
D=c[448]
A.bBB.prototype={
aI(d){var x=this,w=null,v=B.dQ(d),u=new B.av(w,y.F)
u.an(w,y.d)
u=new A.bSi(x.e,x.f,x.r,D.A,x.x,x.y,v,C.c,0,w,w,new B.b0(),u)
u.aH()
u.D(0,w)
return u},
aU(d,e){var x,w=this
y.l.a(e)
e.shD(w.e)
e.sjp(w.f)
e.sp_(w.r)
e.saZ1(D.A)
e.sVL(w.x)
e.saTb(w.y)
x=B.dQ(d)
e.sck(x)
e.saZO(C.c)}}
A.a46.prototype={}
A.bSi.prototype={
shD(d){if(this.M===d)return
this.M=d
this.ae()},
sjp(d){if(this.Y===d)return
this.Y=d
this.ae()},
sp_(d){if(this.W===d)return
this.W=d
this.ae()},
saZ1(d){if(this.ag===d)return
this.ag=d
this.ae()},
sVL(d){if(this.ap===d)return
this.ap=d
this.ae()},
saTb(d){if(this.aF===d)return
this.aF=d
this.ae()},
sck(d){if(this.aE==d)return
this.aE=d
this.ae()},
saZO(d){if(this.aW===d)return
this.aW=d
this.ae()},
gaDV(){switch(this.M.a){case 0:var x=this.aE===C.E
break
case 1:x=this.aW===C.j6
break
default:x=null}return x},
gaDU(){switch(this.M.a){case 0:var x=this.aW===C.j6
break
case 1:x=this.aE===C.E
break
default:x=null}return x},
eK(d){if(!(d.b instanceof A.a46))d.b=new A.a46(null,null,C.H)},
cUD(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.M.a){case 0:x=new B.b8([o,m,n,l])
break
case 1:x=new B.b8([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.mGp()
s=x.$1(p.gaDV()?v:w)
r=x.$1(p.gaDV()?w:v)
q=x.$1(p.gaDU()?t:u)
return new B.b8([s,r,q,x.$1(p.gaDU()?u:t)])},
cmQ(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.Hp){w=x.v$
if(w==null)break
v=w.gc0()
u=C.aD.e4(w.dy,e,v)
t=y.b.a(f.bc(0,u))
s=x.a2.a5(x.ad).na(t)
v=s.a
r=s.b
return new B.x(v,r,v+u.a,r+u.b)}if(!(x instanceof B.bZ)||x.v$==null)break
v=x.v$
v.toString}return new B.x(0,0,0+f.a,0+f.b)},
biw(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.M===C.z,i=j?new B.D(0,a2.b,0,1/0):new B.D(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cXi(B.a([],f)),d=k.a4$,a0=B.ar(k).m("aB.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cUD(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.W
q=C.d.gb3(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cXi(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.W
q=C.d.gb3(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.eKY(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).af$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.z)(g),++p)g[p].dy5(k.aF)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ap-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.loV(g,o,a2.aL(j?new B.F(n,m):new B.F(m,n)),m)},
c7(d){return this.biw(d,this.gcmP(),new A.mGq()).c},
b8(d){var x
switch(this.M.a){case 0:x=this.b7g(new A.mGs())
break
case 1:x=this.c7(new B.D(0,1/0,0,d)).a
break
default:x=null}return x},
b4(d){var x
switch(this.M.a){case 0:x=this.c7(D.cp).a
break
case 1:x=this.c7(new B.D(0,1/0,0,d)).a
break
default:x=null}return x},
b1(d){var x
switch(this.M.a){case 0:x=this.c7(new B.D(0,d,0,1/0)).b
break
case 1:x=this.b7g(new A.mGr())
break
default:x=null}return x},
b2(d){var x
switch(this.M.a){case 0:x=this.c7(new B.D(0,d,0,1/0)).b
break
case 1:x=this.c7(D.cp).b
break
default:x=null}return x},
b7g(d){var x,w=this.a4$,v=B.ar(this).m("aB.1"),u=0
while(w!=null){u=Math.max(u,B.eX(d.$1(w)))
x=w.b
x.toString
w=v.a(x).af$}return u},
hk(d){return this.wG(d)},
bx(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.biw(y.a.a(B.S.prototype.ga6.call(a5)),new A.mGt(),new A.mGu())
a5.fy=a6.c
x=a5.M===C.z
w=x?a5.gH().a:a5.gH().b
v=x?a5.gH().b:a5.gH().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.rlp(a5.ag,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.rlp(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gaDV()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gaDU()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cM(d,e){return this.hR(d,e)},
J(d,e){return this.hq(d,e)}}
A.loV.prototype={}
A.eKY.prototype={}
A.cXi.prototype={
dy5(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.fuC.prototype={
aR(d){var x,w,v
this.dW(d)
x=this.a4$
for(w=y.B;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).af$}},
az(){var x,w,v
this.dT()
x=this.a4$
for(w=y.B;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).af$}}}
A.fuD.prototype={}
var z=a.updateTypes(["o(o)","x(H,D,F)"])
A.mGp.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.mGo.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.mGq.prototype={
$2(d,e){return d.a0(C.aD,e,d.gc0())},
$S:49}
A.mGs.prototype={
$1(d){return d.a0(C.aV,1/0,d.gb7())},
$S:29}
A.mGr.prototype={
$1(d){return d.a0(C.bk,1/0,d.gbm())},
$S:29}
A.mGu.prototype={
$2(d,e){d.br(e,!0)
return d.gH()},
$S:49}
A.mGt.prototype={
$3(d,e,f){return A.teV(d)},
$S:1948};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bSi.prototype,"gcmP",0,3,null,["$3"],["cmQ"],1,0,0)
w(v,"gb7","b8",0)
w(v,"gaJ","b4",0)
w(v,"gbm","b1",0)
w(v,"gbg","b2",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bBB,B.dn)
v(A.a46,B.dW)
v(A.fuC,B.H)
v(A.fuD,A.fuC)
v(A.bSi,A.fuD)
u(B.db,[A.mGp,A.mGo,A.mGs,A.mGr,A.mGt])
u(B.dR,[A.mGq,A.mGu])
u(B.ab,[A.loV,A.eKY,A.cXi])
x(A.fuC,B.aB)
w(A.fuD,B.bh)})()
B.cq(b.typeUniverse,JSON.parse('{"bBB":{"dn":[],"aT":[],"b":[]},"a46":{"dW":["H"],"e6":[],"fp":["H"],"f2":[]},"bSi":{"bh":["H","a46"],"H":[],"aB":["H","a46"],"S":[],"aU":[],"aB.1":"a46","bh.1":"a46","bh.0":"H","aB.0":"H"}}'))
var y={a:B.M("D"),d:B.M("cH"),v:B.M("p<eKY>"),o:B.M("p<cXi>"),h:B.M("p<o>"),F:B.M("av<cH>"),b:B.M("q"),B:B.M("a46"),l:B.M("bSi")}};
(a=>{a["c5mZkorbg103iX4M+hoBCa0FuRc="]=a.current})($__dart_deferred_initializers__);