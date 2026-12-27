((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
i_(d,e,f,g,h,i){return new A.bV6(g,d,i,h,f,e,null)},
vYH(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.L;;x=t){v={}
if(x instanceof E.H4){u=x.gYq()
if(u==null){v=d.fy
if(v==null)v=B.P(B.cA(r+B.bq(d).W(0)+"#"+B.dm(d)))
v=new B.x(0,0,0+v.a,0+v.b)}else v=u.bO(w)
return v}v.a=null
v.b=0
x.ei(new A.oAl(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.P(B.cA(r+B.bq(d).W(0)+"#"+B.dm(d)))
return new B.x(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.eh){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
uYS(d,e,f){var x
switch(d.a){case 0:x=C.pZ
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pZ
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pZ
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pZ
break
default:x=null}return x},
bV6:function bV6(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a8G:function a8G(d,e,f){this.dY$=d
this.aj$=e
this.a=f},
ccr:function ccr(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.O=d
_.a1=e
_.V=f
_.ai=g
_.az=h
_.aH=i
_.aM=j
_.b6=k
_.cI$=l
_.a6$=m
_.bx$=n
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
oAm:function oAm(){},
oAl:function oAl(d){this.a=d},
oAn:function oAn(){},
oAp:function oAp(){},
oAo:function oAo(){},
oAr:function oAr(){},
oAq:function oAq(){},
n05:function n05(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
fwN:function fwN(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
dqE:function dqE(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
hn9:function hn9(){},
hna:function hna(){}},D
B=c[0]
C=c[2]
E=c[437]
A=a.updateHolder(c[399],A)
D=c[482]
A.bV6.prototype={
aF(d){var x=this,w=null,v=B.eg(d),u=new B.au(w,y.F)
u.am(w,y.d)
u=new A.ccr(x.e,x.f,x.r,D.A,x.x,x.y,v,C.c,0,w,w,new B.b4(),u)
u.aD()
u.E(0,w)
return u},
aX(d,e){var x,w=this
y.l.a(e)
e.sfT(w.e)
e.sjU(w.f)
e.squ(w.r)
e.sb5s(D.A)
e.sYa(w.x)
e.sb_G(w.y)
x=B.eg(d)
e.scB(x)
e.sb6h(C.c)}}
A.a8G.prototype={}
A.ccr.prototype={
sfT(d){if(this.O===d)return
this.O=d
this.ah()},
sjU(d){if(this.a1===d)return
this.a1=d
this.ah()},
squ(d){if(this.V===d)return
this.V=d
this.ah()},
sb5s(d){if(this.ai===d)return
this.ai=d
this.ah()},
sYa(d){if(this.az===d)return
this.az=d
this.ah()},
sb_G(d){if(this.aH===d)return
this.aH=d
this.ah()},
scB(d){if(this.aM==d)return
this.aM=d
this.ah()},
sb6h(d){if(this.b6===d)return
this.b6=d
this.ah()},
gaJC(){switch(this.O.a){case 0:var x=this.aM===C.E
break
case 1:x=this.b6===C.kg
break
default:x=null}return x},
gaJB(){switch(this.O.a){case 0:var x=this.b6===C.kg
break
case 1:x=this.aM===C.E
break
default:x=null}return x},
eK(d){if(!(d.b instanceof A.a8G))d.b=new A.a8G(null,null,C.L)},
dfj(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.O.a){case 0:x=new B.bh([o,m,n,l])
break
case 1:x=new B.bh([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.oAm()
s=x.$1(p.gaJC()?v:w)
r=x.$1(p.gaJC()?w:v)
q=x.$1(p.gaJB()?t:u)
return new B.bh([s,r,q,x.$1(p.gaJB()?u:t)])},
cF9(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.H4){w=x.u$
if(w==null)break
v=w.gbU()
u=C.aE.e5(w.dy,e,v)
t=y.b.a(f.bd(0,u))
s=x.a3.a5(x.af).nQ(t)
v=s.a
r=s.b
return new B.x(v,r,v+u.a,r+u.b)}if(!(x instanceof B.bT)||x.u$==null)break
v=x.u$
v.toString}return new B.x(0,0,0+f.a,0+f.b)},
brX(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.O===C.y,i=j?new B.A(0,a2.b,0,1/0):new B.A(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.dqE(B.a([],f)),d=k.a6$,a0=B.av(k).n("aF.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.dfj(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb5(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.dqE(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb5(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.fwN(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).aj$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.D)(g),++p)g[p].dXd(k.aH)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.az-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.n05(g,o,a2.aL(j?new B.F(n,m):new B.F(m,n)),m)},
c_(d){return this.brX(d,this.gcF8(),new A.oAn()).c},
bb(d){var x
switch(this.O.a){case 0:x=this.bfv(new A.oAp())
break
case 1:x=this.c_(new B.A(0,1/0,0,d)).a
break
default:x=null}return x},
b4(d){var x
switch(this.O.a){case 0:x=this.c_(D.cw).a
break
case 1:x=this.c_(new B.A(0,1/0,0,d)).a
break
default:x=null}return x},
aT(d){var x
switch(this.O.a){case 0:x=this.c_(new B.A(0,d,0,1/0)).b
break
case 1:x=this.bfv(new A.oAo())
break
default:x=null}return x},
aV(d){var x
switch(this.O.a){case 0:x=this.c_(new B.A(0,d,0,1/0)).b
break
case 1:x=this.c_(D.cw).b
break
default:x=null}return x},
bfv(d){var x,w=this.a6$,v=B.av(this).n("aF.1"),u=0
while(w!=null){u=Math.max(u,B.fp(d.$1(w)))
x=w.b
x.toString
w=v.a(x).aj$}return u},
fj(d){return this.vr(d)},
bs(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.brX(y.a.a(B.U.prototype.ga4.call(a5)),new A.oAq(),new A.oAr())
a5.fy=a6.c
x=a5.O===C.y
w=x?a5.gH().a:a5.gH().b
v=x?a5.gH().b:a5.gH().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.uYS(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.a1
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.uYS(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gaJC()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gaJB()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cs(d,e){return this.hZ(d,e)},
I(d,e){return this.hE(d,e)}}
A.n05.prototype={}
A.fwN.prototype={}
A.dqE.prototype={
dXd(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.hn9.prototype={
aN(d){var x,w,v
this.dM(d)
x=this.a6$
for(w=y.B;x!=null;){x.aN(d)
v=x.b
v.toString
x=w.a(v).aj$}},
aB(){var x,w,v
this.dH()
x=this.a6$
for(w=y.B;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).aj$}}}
A.hna.prototype={}
var z=a.updateTypes(["n(n)","x(H,A,F)"])
A.oAm.prototype={
$1(d){return Math.max(0,d)},
$S:7}
A.oAl.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:38}
A.oAn.prototype={
$2(d,e){return d.a0(C.aE,e,d.gbU())},
$S:45}
A.oAp.prototype={
$1(d){return d.a0(C.aV,1/0,d.gb3())},
$S:28}
A.oAo.prototype={
$1(d){return d.a0(C.bA,1/0,d.gbi())},
$S:28}
A.oAr.prototype={
$2(d,e){d.bo(e,!0)
return d.gH()},
$S:45}
A.oAq.prototype={
$3(d,e,f){return A.vYH(d)},
$S:2051};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.ccr.prototype,"gcF8",0,3,null,["$3"],["cF9"],1,0,0)
w(v,"gb3","bb",0)
w(v,"gaI","b4",0)
w(v,"gbi","aT",0)
w(v,"gb8","aV",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bV6,B.dG)
v(A.a8G,B.ef)
v(A.hn9,B.H)
v(A.hna,A.hn9)
v(A.ccr,A.hna)
u(B.dn,[A.oAm,A.oAl,A.oAp,A.oAo,A.oAq])
u(B.e9,[A.oAn,A.oAr])
u(B.af,[A.n05,A.fwN,A.dqE])
x(A.hn9,B.aF)
w(A.hna,B.bt)})()
B.cB(b.typeUniverse,JSON.parse('{"bV6":{"dG":[],"aU":[],"b":[]},"a8G":{"ef":["H"],"eh":[],"fO":["H"],"fn":[]},"ccr":{"bt":["H","a8G"],"H":[],"aF":["H","a8G"],"U":[],"aX":[],"aF.1":"a8G","bt.1":"a8G","bt.0":"H","aF.0":"H"}}'))
var y={a:B.Q("A"),d:B.Q("cv"),v:B.Q("o<fwN>"),o:B.Q("o<dqE>"),h:B.Q("o<n>"),F:B.Q("au<cv>"),b:B.Q("q"),B:B.Q("a8G"),l:B.Q("ccr")}};
(a=>{a["pcGzfzWNpMHfqT1SxcJynmQuBxI="]=a.current})($__dart_deferred_initializers__);