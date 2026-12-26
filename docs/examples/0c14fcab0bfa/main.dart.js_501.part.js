((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i9(d,e,f,g,h,i){return new A.blx(g,d,i,h,f,e,null)},
qq5(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.E;;x=t){v={}
if(x instanceof E.EF){u=x.ga__()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cm(r+B.b3(d).N(0)+"#"+B.d3(d)))
v=new B.w(0,0,0+v.a,0+v.b)}else v=u.bN(w)
return v}v.a=null
v.b=0
x.dT(new A.lmQ(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cm(r+B.b3(d).N(0)+"#"+B.d3(d)))
return new B.w(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e4){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
pA9(d,e,f){var x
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
blx:function blx(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a_v:function a_v(d,e,f){this.dC$=d
this.ac$=e
this.a=f},
bzP:function bzP(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.I=d
_.X=e
_.V=f
_.af=g
_.ap=h
_.aK=i
_.aN=j
_.bb=k
_.cu$=l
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
lmR:function lmR(){},
lmQ:function lmQ(d){this.a=d},
lmS:function lmS(){},
lmU:function lmU(){},
lmT:function lmT(){},
lmW:function lmW(){},
lmV:function lmV(){},
khR:function khR(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
edv:function edv(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cxO:function cxO(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eUF:function eUF(){},
eUG:function eUG(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[338],A)
E=c[373]
D=c[413]
A.blx.prototype={
aI(d){var x=this,w=null,v=B.dH(d),u=new B.aw(w,y.F)
u.an(w,y.d)
u=new A.bzP(x.e,x.f,x.r,D.F,x.x,x.y,v,C.c,0,w,w,new B.b0(),u)
u.aH()
u.D(0,w)
return u},
aW(d,e){var x,w=this
y.l.a(e)
e.shD(w.e)
e.sja(w.f)
e.soQ(w.r)
e.saSg(D.F)
e.sSD(w.x)
e.saMq(w.y)
x=B.dH(d)
e.sc3(x)
e.saT2(C.c)}}
A.a_v.prototype={}
A.bzP.prototype={
shD(d){if(this.I===d)return
this.I=d
this.ae()},
sja(d){if(this.X===d)return
this.X=d
this.ae()},
soQ(d){if(this.V===d)return
this.V=d
this.ae()},
saSg(d){if(this.af===d)return
this.af=d
this.ae()},
sSD(d){if(this.ap===d)return
this.ap=d
this.ae()},
saMq(d){if(this.aK===d)return
this.aK=d
this.ae()},
sc3(d){if(this.aN==d)return
this.aN=d
this.ae()},
saT2(d){if(this.bb===d)return
this.bb=d
this.ae()},
gaxW(){switch(this.I.a){case 0:var x=this.aN===C.C
break
case 1:x=this.bb===C.iw
break
default:x=null}return x},
gaxV(){switch(this.I.a){case 0:var x=this.bb===C.iw
break
case 1:x=this.aN===C.C
break
default:x=null}return x},
ex(d){if(!(d.b instanceof A.a_v))d.b=new A.a_v(null,null,C.E)},
cF8(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.I.a){case 0:x=new B.d2([o,m,n,l])
break
case 1:x=new B.d2([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.lmR()
s=x.$1(p.gaxW()?v:w)
r=x.$1(p.gaxW()?w:v)
q=x.$1(p.gaxV()?t:u)
return new B.d2([s,r,q,x.$1(p.gaxV()?u:t)])},
c9y(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.EF){w=x.v$
if(w==null)break
v=w.gc_()
u=C.aA.dW(w.dy,e,v)
t=y.b.a(f.b6(0,u))
s=x.a4.a5(x.aj).nt(t)
v=s.a
r=s.b
return new B.w(v,r,v+u.a,r+u.b)}if(!(x instanceof B.bX)||x.v$==null)break
v=x.v$
v.toString}return new B.w(0,0,0+f.a,0+f.b)},
bap(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.I===C.x,i=j?new B.C(0,a2.b,0,1/0):new B.C(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cxO(B.a([],f)),d=k.a1$,a0=B.ap(k).m("az.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cF8(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cxO(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.edv(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ac$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].df7(k.aK)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ap-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.khR(g,o,a2.aJ(j?new B.D(n,m):new B.D(m,n)),m)},
c4(d){return this.bap(d,this.gc9x(),new A.lmS()).c},
b5(d){var x
switch(this.I.a){case 0:x=this.b_S(new A.lmU())
break
case 1:x=this.c4(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
b_(d){var x
switch(this.I.a){case 0:x=this.c4(D.c6).a
break
case 1:x=this.c4(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
aX(d){var x
switch(this.I.a){case 0:x=this.c4(new B.C(0,d,0,1/0)).b
break
case 1:x=this.b_S(new A.lmT())
break
default:x=null}return x},
aZ(d){var x
switch(this.I.a){case 0:x=this.c4(new B.C(0,d,0,1/0)).b
break
case 1:x=this.c4(D.c6).b
break
default:x=null}return x},
b_S(d){var x,w=this.a1$,v=B.ap(this).m("az.1"),u=0
while(w!=null){u=Math.max(u,B.eR(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ac$}return u},
ht(d){return this.wH(d)},
bt(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.bap(y.a.a(B.P.prototype.ga6.call(a5)),new A.lmV(),new A.lmW())
a5.fy=a6.c
x=a5.I===C.x
w=x?a5.gH().a:a5.gH().b
v=x?a5.gH().b:a5.gH().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.pA9(a5.af,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.X
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.pA9(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gaxW()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gaxV()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cG(d,e){return this.hR(d,e)},
K(d,e){return this.hv(d,e)}}
A.khR.prototype={}
A.edv.prototype={}
A.cxO.prototype={
df7(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.eUF.prototype={
aU(d){var x,w,v
this.dI(d)
x=this.a1$
for(w=y.B;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ac$}},
aB(){var x,w,v
this.dJ()
x=this.a1$
for(w=y.B;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ac$}}}
A.eUG.prototype={}
var z=a.updateTypes(["p(p)","w(H,C,D)"])
A.lmR.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.lmQ.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:31}
A.lmS.prototype={
$2(d,e){return d.Z(C.aA,e,d.gc_())},
$S:50}
A.lmU.prototype={
$1(d){return d.Z(C.aR,1/0,d.gb3())},
$S:32}
A.lmT.prototype={
$1(d){return d.Z(C.be,1/0,d.gbf())},
$S:32}
A.lmW.prototype={
$2(d,e){d.bm(e,!0)
return d.gH()},
$S:50}
A.lmV.prototype={
$3(d,e,f){return A.qq5(d)},
$S:1856};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bzP.prototype,"gc9x",0,3,null,["$3"],["c9y"],1,0,0)
w(v,"gb3","b5",0)
w(v,"gaD","b_",0)
w(v,"gbf","aX",0)
w(v,"gbc","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.blx,B.dr)
v(A.a_v,B.dQ)
v(A.eUF,B.H)
v(A.eUG,A.eUF)
v(A.bzP,A.eUG)
u(B.d5,[A.lmR,A.lmQ,A.lmU,A.lmT,A.lmV])
u(B.dR,[A.lmS,A.lmW])
u(B.a8,[A.khR,A.edv,A.cxO])
x(A.eUF,B.az)
w(A.eUG,B.bg)})()
B.cv(b.typeUniverse,JSON.parse('{"blx":{"dr":[],"aQ":[],"b":[]},"a_v":{"dQ":["H"],"e4":[],"f9":["H"],"eM":[]},"bzP":{"bg":["H","a_v"],"H":[],"az":["H","a_v"],"P":[],"aR":[],"az.1":"a_v","bg.1":"a_v","bg.0":"H","az.0":"H"}}'))
var y={a:B.M("C"),d:B.M("cC"),v:B.M("o<edv>"),o:B.M("o<cxO>"),h:B.M("o<p>"),F:B.M("aw<cC>"),b:B.M("q"),B:B.M("a_v"),l:B.M("bzP")}};
(a=>{a["bbcP6emIfGGaVV493moDm+R8/6w="]=a.current})($__dart_deferred_initializers__);