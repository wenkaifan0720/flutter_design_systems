((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
lX(d,e,f,g,h,i){return new A.c4Y(g,d,i,h,f,e,null)},
wXH(d){var x,w,v,u,t,s,r,q="RenderBox was not laid out: "
for(x=y.O,w=d,v=C.P;;w=s){u={}
if(x.b(w)){t=w.ga_S()
if(t==null){x=d.fy
if(x==null)x=B.N(B.cD(q+B.bq(d).Y(0)+"#"+B.dq(d)))
x=new B.y(0,0,0+x.a,0+x.b)}else x=t.bW(v)
return x}u.a=null
u.b=0
w.eh(new A.pWx(u))
s=u.a
if(u.b!==1||s==null){x=d.fy
if(x==null)x=B.N(B.cD(q+B.bq(d).Y(0)+"#"+B.dq(d)))
return new B.y(0,0,0+x.a,0+x.b)}r=s.b
if(r instanceof B.eu){u=r.a
v=new B.p(v.a+u.a,v.b+u.b)}}},
vWH(d,e,f){var x
switch(d.a){case 0:x=C.t8
break
case 1:x=new B.r(e,0)
break
case 2:x=new B.r(e/2,0)
break
case 3:x=f>1?new B.r(0,e/(f-1)):C.t8
break
case 4:if(f>0){x=e/f
x=new B.r(x/2,x)}else x=C.t8
break
case 5:if(f>0){x=e/(f+1)
x=new B.r(x,x)}else x=C.t8
break
default:x=null}return x},
c4Y:function c4Y(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a8a:function a8a(d,e,f){this.ef$=d
this.ar$=e
this.a=f},
cqX:function cqX(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.O=d
_.a2=e
_.X=f
_.al=g
_.az=h
_.aO=i
_.aQ=j
_.b7=k
_.cU$=l
_.ac$=m
_.bQ$=n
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
pWy:function pWy(){},
pWx:function pWx(d){this.a=d},
pWw:function pWw(){},
pWA:function pWA(){},
pWz:function pWz(){},
pWC:function pWC(){},
pWB:function pWB(){},
ogz:function ogz(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hdd:function hdd(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
dL_:function dL_(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
idB:function idB(){},
idC:function idC(){}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[420],A)
D=c[475]
A.c4Y.prototype={
aI(d){var x=this,w=null,v=B.ev(d),u=new B.as(w,y.V)
u.ap(w,y.v)
u=new A.cqX(x.e,x.f,x.r,D.F,x.x,x.y,v,C.c,0,w,w,new B.b2(),u)
u.aH()
u.F(0,w)
return u},
b_(d,e){var x,w=this
y.M.a(e)
e.shd(w.e)
e.skd(w.f)
e.sul(w.r)
e.sbaf(D.F)
e.sQp(w.x)
e.sb4m(w.y)
x=B.ev(d)
e.scX(x)
e.sbbf(C.c)}}
A.a8a.prototype={}
A.cqX.prototype={
shd(d){if(this.O===d)return
this.O=d
this.aq()},
skd(d){if(this.a2===d)return
this.a2=d
this.aq()},
sul(d){if(this.X===d)return
this.X=d
this.aq()},
sbaf(d){if(this.al===d)return
this.al=d
this.aq()},
sQp(d){if(this.az===d)return
this.az=d
this.aq()},
sb4m(d){if(this.aO===d)return
this.aO=d
this.aq()},
scX(d){if(this.aQ==d)return
this.aQ=d
this.aq()},
sbbf(d){if(this.b7===d)return
this.b7=d
this.aq()},
gaNE(){switch(this.O.a){case 0:var x=this.aQ===C.I
break
case 1:x=this.b7===C.kD
break
default:x=null}return x},
gaND(){switch(this.O.a){case 0:var x=this.b7===C.kD
break
case 1:x=this.aQ===C.I
break
default:x=null}return x},
ff(d){if(!(d.b instanceof A.a8a))d.b=new A.a8a(null,null,C.P)},
ds9(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.O.a){case 0:x=new B.a4([o,m,n,l])
break
case 1:x=new B.a4([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.pWy()
s=x.$1(p.gaNE()?v:w)
r=x.$1(p.gaNE()?w:v)
q=x.$1(p.gaND()?t:u)
return new B.a4([s,r,q,x.$1(p.gaND()?u:t)])},
cPZ(d,e,f){var x,w,v,u,t,s,r
for(x=y.O,w=d;;w=r){if(x.b(w)){v=w.u$
if(v==null)break
x=v.gbZ()
u=C.aG.e0(v.dy,e,x)
t=y.H.a(f.be(0,u))
s=w.gkd().a7(w.gcX()).oC(t)
x=s.a
r=s.b
return new B.y(x,r,x+u.a,r+u.b)}if(!(w instanceof B.bW)||w.u$==null)break
r=w.u$
r.toString}return new B.y(0,0,0+f.a,0+f.b)},
bln(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.O===C.y,i=k.blm(a2),h=j?a2.b:a2.d,g=B.a([],y.b),f=y.X,e=new A.dL_(B.a([],f)),d=k.ac$,a0=B.ar(k).m("aI.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.ds9(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.X
q=C.d.gbg(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.dL_(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.X
q=C.d.gbg(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.hdd(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ar$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.w)(g),++p)g[p].e9G(k.aO)
o=B.a([],y.n)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.az-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.ogz(g,o,a2.aS(j?new B.F(n,m):new B.F(m,n)),m)},
blm(d){return this.O===C.y?new B.C(0,d.b,0,1/0):new B.C(0,1/0,0,d.d)},
Rl(d){return this.bln(d,this.gcPY(),new A.pWw())},
c6(d){return this.Rl(d).c},
hT(d,e){var x,w,v,u,t,s,r=this.blm(d)
for(x=new B.zn(this.aTi(this.Rl(d)).a()),w=null;x.A();){v=x.b
u=v.a
t=v.b
s=C.yf.e0(u.dy,new B.r(r,e),u.gLc())
if(s==null)continue
v=w==null?1/0:w
w=Math.min(v,s+t.b)}return w},
bf(d){var x
switch(this.O.a){case 0:x=this.bla(new A.pWA())
break
case 1:x=this.Rl(new B.C(0,1/0,0,d)).c.a
break
default:x=null}return x},
b6(d){var x
switch(this.O.a){case 0:x=this.Rl(D.cs).c.a
break
case 1:x=this.Rl(new B.C(0,1/0,0,d)).c.a
break
default:x=null}return x},
b0(d){var x
switch(this.O.a){case 0:x=this.Rl(new B.C(0,d,0,1/0)).c.b
break
case 1:x=this.bla(new A.pWz())
break
default:x=null}return x},
aY(d){var x
switch(this.O.a){case 0:x=this.Rl(new B.C(0,d,0,1/0)).c.b
break
case 1:x=this.Rl(D.cs).c.b
break
default:x=null}return x},
bla(d){var x,w=this.ac$,v=B.ar(this).m("aI.1"),u=0
while(w!=null){u=Math.max(u,B.fy(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ar$}return u},
f1(d){return this.w_(d)},
bB(){var x,w,v,u,t,s=this,r=s.bln(y.k.a(B.X.prototype.ga8.call(s)),new A.pWB(),new A.pWC())
s.fy=r.c
for(x=new B.zn(s.aTi(r).a()),w=y.s;x.A();){v=x.b
u=v.a
t=v.b
v=u.b
v.toString
w.a(v).a=t}},
aTi(d){return new B.tA(this.dmr(d),y.w)},
dmr(d){var x=this
return function(){var w=d
var v=0,u=1,t=[],s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,a0,a1,a2,a3,a4,a5,a6,a7,a8
return function $async$aTi(a9,b0,b1){if(b0===1){t.push(b1)
v=u}for(;;)switch(v){case 0:a0=w.c
a1=x.O===C.y
a2=a1?a0.a:a0.b
a3=a1?a0.b:a0.a
a4=Math.max(0,a3-w.d)
a5=w.a
a6=A.vWH(x.al,a4,a5.length)
a7=a6.a
a8=a6.b
s=w.b,r=a7,q=0
case 2:if(!(q<a5.length)){v=4
break}p=a5[q]
o=s[q]
r+=o+(q===0?0:a8)
o=p.a
n=A.vWH(x.a2,Math.max(0,a2-p.b),o.length)
m=n.a
l=n.b
k=m,j=0
case 5:if(!(j<o.length)){v=7
break}i=o[j]
h=j===0?0:l
k+=i.e+h
g=x.gaNE()?a2-k-i.b:k
f=r+i.f
e=x.gaND()?a3-f-i.c:f
h=a1?new B.p(g,e):new B.p(e,g)
v=8
return a9.b=new B.r(i.a,h),1
case 8:k+=i.b
case 6:++j
v=5
break
case 7:r+=p.c
case 3:++q
v=2
break
case 4:return 0
case 1:return a9.c=t.at(-1),3}}}},
cD(d,e){return this.iX(d,e)},
J(d,e){return this.iv(d,e)}}
A.ogz.prototype={}
A.hdd.prototype={}
A.dL_.prototype={
e9G(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.idB.prototype={
aT(d){var x,w,v
this.dR(d)
x=this.ac$
for(w=y.s;x!=null;){x.aT(d)
v=x.b
v.toString
x=w.a(v).ar$}},
aG(){var x,w,v
this.dS()
x=this.ac$
for(w=y.s;x!=null;){x.aG()
v=x.b
v.toString
x=w.a(v).ar$}}}
A.idC.prototype={}
var z=a.updateTypes(["o(o)","y(G,C,F)"])
A.pWy.prototype={
$1(d){return Math.max(0,d)},
$S:7}
A.pWx.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:39}
A.pWw.prototype={
$2(d,e){return d.a3(C.aG,e,d.gbZ())},
$S:38}
A.pWA.prototype={
$1(d){return d.a3(C.aZ,1/0,d.gb5())},
$S:24}
A.pWz.prototype={
$1(d){return d.a3(C.bN,1/0,d.gbp())},
$S:24}
A.pWC.prototype={
$2(d,e){d.by(e,!0)
return d.gI()},
$S:38}
A.pWB.prototype={
$3(d,e,f){return A.wXH(d)},
$S:2073};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.cqX.prototype,"gcPY",0,3,null,["$3"],["cPZ"],1,0,0)
w(v,"gb5","bf",0)
w(v,"gaM","b6",0)
w(v,"gbp","b0",0)
w(v,"gbd","aY",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.c4Y,B.dW)
v(A.a8a,B.eE)
v(A.idB,B.G)
v(A.idC,A.idB)
v(A.cqX,A.idC)
u(B.ds,[A.pWy,A.pWx,A.pWA,A.pWz,A.pWB])
u(B.ep,[A.pWw,A.pWC])
u(B.ah,[A.ogz,A.hdd,A.dL_])
x(A.idB,B.aI)
w(A.idC,B.bI)})()
B.cL(b.typeUniverse,JSON.parse('{"c4Y":{"dW":[],"aO":[],"b":[]},"a8a":{"eE":["G"],"eu":[],"hn":["G"],"fQ":[]},"cqX":{"bI":["G","a8a"],"G":[],"aI":["G","a8a"],"X":[],"aP":[],"aI.1":"a8a","bI.1":"a8a","bI.0":"G","aI.0":"G"}}'))
var y=(function rtii(){var x=B.O
return{k:x("C"),v:x("cx"),X:x("n<hdd>"),b:x("n<dL_>"),n:x("n<o>"),V:x("as<cx>"),H:x("p"),O:x("BE"),s:x("a8a"),M:x("cqX"),w:x("tA<+(G,p)>")}})()};
(a=>{a["6f41HUYmhkjxvKRDzBnErqm71Z4="]=a.current})($__dart_deferred_initializers__);