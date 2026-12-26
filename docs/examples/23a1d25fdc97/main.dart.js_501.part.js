((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i8(d,e,f,g,h,i){return new A.blI(g,d,i,h,f,e,null)},
qru(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.E;;x=t){v={}
if(x instanceof E.EI){u=x.ga_8()
if(u==null){v=d.fy
if(v==null)v=B.N(B.ck(r+B.b4(d).O(0)+"#"+B.d3(d)))
v=new B.w(0,0,0+v.a,0+v.b)}else v=u.bN(w)
return v}v.a=null
v.b=0
x.dS(new A.lnM(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.ck(r+B.b4(d).O(0)+"#"+B.d3(d)))
return new B.w(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e4){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
pBr(d,e,f){var x
switch(d.a){case 0:x=C.pg
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pg
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pg
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pg
break
default:x=null}return x},
blI:function blI(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a_A:function a_A(d,e,f){this.dC$=d
this.ad$=e
this.a=f},
bA0:function bA0(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.I=d
_.X=e
_.U=f
_.af=g
_.ao=h
_.aK=i
_.aN=j
_.ba=k
_.ct$=l
_.a1$=m
_.bf$=n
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
lnN:function lnN(){},
lnM:function lnM(d){this.a=d},
lnO:function lnO(){},
lnQ:function lnQ(){},
lnP:function lnP(){},
lnS:function lnS(){},
lnR:function lnR(){},
kiJ:function kiJ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
edR:function edR(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cy3:function cy3(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eV4:function eV4(){},
eV5:function eV5(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[338],A)
E=c[373]
D=c[413]
A.blI.prototype={
aH(d){var x=this,w=null,v=B.dI(d),u=new B.aw(w,y.F)
u.an(w,y.d)
u=new A.bA0(x.e,x.f,x.r,D.F,x.x,x.y,v,C.c,0,w,w,new B.b0(),u)
u.aG()
u.D(0,w)
return u},
aW(d,e){var x,w=this
y.l.a(e)
e.shD(w.e)
e.sjb(w.f)
e.soR(w.r)
e.saSs(D.F)
e.sSI(w.x)
e.saMD(w.y)
x=B.dI(d)
e.sc4(x)
e.saTf(C.c)}}
A.a_A.prototype={}
A.bA0.prototype={
shD(d){if(this.I===d)return
this.I=d
this.ac()},
sjb(d){if(this.X===d)return
this.X=d
this.ac()},
soR(d){if(this.U===d)return
this.U=d
this.ac()},
saSs(d){if(this.af===d)return
this.af=d
this.ac()},
sSI(d){if(this.ao===d)return
this.ao=d
this.ac()},
saMD(d){if(this.aK===d)return
this.aK=d
this.ac()},
sc4(d){if(this.aN==d)return
this.aN=d
this.ac()},
saTf(d){if(this.ba===d)return
this.ba=d
this.ac()},
gay7(){switch(this.I.a){case 0:var x=this.aN===C.C
break
case 1:x=this.ba===C.ix
break
default:x=null}return x},
gay6(){switch(this.I.a){case 0:var x=this.ba===C.ix
break
case 1:x=this.aN===C.C
break
default:x=null}return x},
ey(d){if(!(d.b instanceof A.a_A))d.b=new A.a_A(null,null,C.E)},
cFB(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.I.a){case 0:x=new B.cZ([o,m,n,l])
break
case 1:x=new B.cZ([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.lnN()
s=x.$1(p.gay7()?v:w)
r=x.$1(p.gay7()?w:v)
q=x.$1(p.gay6()?t:u)
return new B.cZ([s,r,q,x.$1(p.gay6()?u:t)])},
c9W(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.EI){w=x.v$
if(w==null)break
v=w.gbY()
u=C.aA.dW(w.dy,e,v)
t=y.b.a(f.b6(0,u))
s=x.a4.a6(x.aj).nu(t)
v=s.a
r=s.b
return new B.w(v,r,v+u.a,r+u.b)}if(!(x instanceof B.bX)||x.v$==null)break
v=x.v$
v.toString}return new B.w(0,0,0+f.a,0+f.b)},
baC(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.I===C.x,i=j?new B.C(0,a2.b,0,1/0):new B.C(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cy3(B.a([],f)),d=k.a1$,a0=B.ap(k).m("az.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cFB(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.U
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cy3(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.U
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.edR(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].dfA(k.aK)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ao-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.kiJ(g,o,a2.aJ(j?new B.D(n,m):new B.D(m,n)),m)},
c2(d){return this.baC(d,this.gc9V(),new A.lnO()).c},
b5(d){var x
switch(this.I.a){case 0:x=this.b04(new A.lnQ())
break
case 1:x=this.c2(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
b_(d){var x
switch(this.I.a){case 0:x=this.c2(D.c6).a
break
case 1:x=this.c2(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
aX(d){var x
switch(this.I.a){case 0:x=this.c2(new B.C(0,d,0,1/0)).b
break
case 1:x=this.b04(new A.lnP())
break
default:x=null}return x},
aZ(d){var x
switch(this.I.a){case 0:x=this.c2(new B.C(0,d,0,1/0)).b
break
case 1:x=this.c2(D.c6).b
break
default:x=null}return x},
b04(d){var x,w=this.a1$,v=B.ap(this).m("az.1"),u=0
while(w!=null){u=Math.max(u,B.eS(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hu(d){return this.wI(d)},
bs(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.baC(y.a.a(B.P.prototype.ga5.call(a5)),new A.lnR(),new A.lnS())
a5.fy=a6.c
x=a5.I===C.x
w=x?a5.gH().a:a5.gH().b
v=x?a5.gH().b:a5.gH().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.pBr(a5.af,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.X
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.pBr(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gay7()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gay6()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cG(d,e){return this.hT(d,e)},
K(d,e){return this.hw(d,e)}}
A.kiJ.prototype={}
A.edR.prototype={}
A.cy3.prototype={
dfA(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.eV4.prototype={
aU(d){var x,w,v
this.dI(d)
x=this.a1$
for(w=y.B;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aB(){var x,w,v
this.dJ()
x=this.a1$
for(w=y.B;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eV5.prototype={}
var z=a.updateTypes(["p(p)","w(H,C,D)"])
A.lnN.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.lnM.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:31}
A.lnO.prototype={
$2(d,e){return d.Z(C.aA,e,d.gbY())},
$S:50}
A.lnQ.prototype={
$1(d){return d.Z(C.aR,1/0,d.gb3())},
$S:33}
A.lnP.prototype={
$1(d){return d.Z(C.be,1/0,d.gbe())},
$S:33}
A.lnS.prototype={
$2(d,e){d.bl(e,!0)
return d.gH()},
$S:50}
A.lnR.prototype={
$3(d,e,f){return A.qru(d)},
$S:1862};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bA0.prototype,"gc9V",0,3,null,["$3"],["c9W"],1,0,0)
w(v,"gb3","b5",0)
w(v,"gaD","b_",0)
w(v,"gbe","aX",0)
w(v,"gbc","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.blI,B.ds)
v(A.a_A,B.dQ)
v(A.eV4,B.H)
v(A.eV5,A.eV4)
v(A.bA0,A.eV5)
u(B.d5,[A.lnN,A.lnM,A.lnQ,A.lnP,A.lnR])
u(B.dR,[A.lnO,A.lnS])
u(B.a8,[A.kiJ,A.edR,A.cy3])
x(A.eV4,B.az)
w(A.eV5,B.bg)})()
B.cv(b.typeUniverse,JSON.parse('{"blI":{"ds":[],"aQ":[],"b":[]},"a_A":{"dQ":["H"],"e4":[],"f7":["H"],"eM":[]},"bA0":{"bg":["H","a_A"],"H":[],"az":["H","a_A"],"P":[],"aR":[],"az.1":"a_A","bg.1":"a_A","bg.0":"H","az.0":"H"}}'))
var y={a:B.M("C"),d:B.M("cD"),v:B.M("o<edR>"),o:B.M("o<cy3>"),h:B.M("o<p>"),F:B.M("aw<cD>"),b:B.M("q"),B:B.M("a_A"),l:B.M("bA0")}};
(a=>{a["N5nwQAk+sSjE0SoeFIa4yY4YkMQ="]=a.current})($__dart_deferred_initializers__);