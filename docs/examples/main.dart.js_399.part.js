((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
fF(d,e,f,g){return new A.bZt(g,f,e,d,null)},
kg1(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.M;;x=t){v={}
if(x instanceof F.tH){u=x.gHx()
if(u==null){v=d.fy
if(v==null)v=B.O(B.bA(r+B.aM(d).D(0)+"#"+B.ch(d)))
v=new B.D(0,0,0+v.a,0+v.b)}else v=u.cw(w)
return v}v.a=null
v.b=0
x.dg(new A.edw(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.O(B.bA(r+B.aM(d).D(0)+"#"+B.ch(d)))
return new B.D(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.dM){v=s.a
w=new B.t(w.a+v.a,w.b+v.b)}}},
jKJ(d,e,f){var x
switch(d.a){case 0:x=C.uZ
break
case 1:x=new B.w(e,0)
break
case 2:x=new B.w(e/2,0)
break
case 3:x=f>1?new B.w(0,e/(f-1)):C.uZ
break
case 4:if(f>0){x=e/f
x=new B.w(x/2,x)}else x=C.uZ
break
case 5:if(f>0){x=e/(f+1)
x=new B.w(x,x)}else x=C.uZ
break
default:x=null}return x},
bZt:function bZt(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
FX:function FX(d,e,f){this.dr$=d
this.a7$=e
this.a=f},
b47:function b47(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.E=d
_.U=e
_.a4=f
_.ae=g
_.ak=h
_.aJ=i
_.aF=j
_.N=k
_.c4$=l
_.Y$=m
_.bo$=n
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
edx:function edx(){},
edw:function edw(d){this.a=d},
edy:function edy(){},
edA:function edA(){},
edz:function edz(){},
edC:function edC(){},
edB:function edB(){},
fLn:function fLn(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
cEh:function cEh(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
bpM:function bpM(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
cJi:function cJi(){},
cJj:function cJj(){}},F,D
B=c[0]
C=c[2]
E=c[500]
A=a.updateHolder(c[277],A)
F=c[284]
D=c[309]
A.bZt.prototype={
aB(d){var x=B.cS(d)
x=new A.b47(C.H,D.Z,this.r,D.Z,this.x,this.y,x,C.d,0,null,null,new B.b3(),B.aT())
x.aA()
x.C(0,null)
return x},
aM(d,e){var x
e.shf(C.H)
e.skr(D.Z)
e.soU(this.r)
e.sart(D.Z)
e.sIE(this.x)
e.san3(this.y)
x=B.cS(d)
e.sbK(x)
e.sas4(C.d)}}
A.FX.prototype={}
A.b47.prototype={
shf(d){if(this.E===d)return
this.E=d
this.a8()},
skr(d){if(this.U===d)return
this.U=d
this.a8()},
soU(d){if(this.a4===d)return
this.a4=d
this.a8()},
sart(d){if(this.ae===d)return
this.ae=d
this.a8()},
sIE(d){if(this.ak===d)return
this.ak=d
this.a8()},
san3(d){if(this.aJ===d)return
this.aJ=d
this.a8()},
sbK(d){if(this.aF==d)return
this.aF=d
this.a8()},
sas4(d){if(this.N===d)return
this.N=d
this.a8()},
gacV(){switch(this.E.a){case 0:var x=this.aF===C.E
break
case 1:x=this.N===C.jW
break
default:x=null}return x},
gacU(){switch(this.E.a){case 0:var x=this.N===C.jW
break
case 1:x=this.aF===C.E
break
default:x=null}return x},
eB(d){if(!(d.b instanceof A.FX))d.b=new A.FX(null,null,C.M)},
bKc(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.E.a){case 0:x=new B.dV([o,m,n,l])
break
case 1:x=new B.dV([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.edx()
s=x.$1(p.gacV()?v:w)
r=x.$1(p.gacV()?w:v)
q=x.$1(p.gacU()?t:u)
return new B.dV([s,r,q,x.$1(p.gacU()?u:t)])},
bmB(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof F.tH){w=x.H$
if(w==null)break
v=w.gc9()
u=C.aB.df(w.dy,e,v)
t=y.b.a(f.aX(0,u))
s=x.aa.P(x.aq).ky(t)
v=s.a
r=s.b
return new B.D(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jf)||x.H$==null)break
v=x.H$
v.toString}return new B.D(0,0,0+f.a,0+f.b)},
aFi(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.E===C.H,i=j?new B.A(0,a2.b,0,1/0):new B.A(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.B),f=y.v,e=new A.bpM(B.a([],f)),d=k.Y$,a0=B.a4(k).k("aq.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.bKc(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.a4
q=C.e.gb0(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.bpM(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.a4
q=C.e.gb0(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.cEh(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).a7$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.F)(g),++p)g[p].c81(k.aJ)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ak-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.fLn(g,o,a2.aR(j?new B.K(n,m):new B.K(m,n)),m)},
bY(d){return this.aFi(d,this.gbmA(),new A.edy()).c},
aV(d){var x
switch(this.E.a){case 0:x=this.ay2(new A.edA())
break
case 1:x=this.bY(new B.A(0,1/0,0,d)).a
break
default:x=null}return x},
aK(d){var x
switch(this.E.a){case 0:x=this.bY(E.eN).a
break
case 1:x=this.bY(new B.A(0,1/0,0,d)).a
break
default:x=null}return x},
aI(d){var x
switch(this.E.a){case 0:x=this.bY(new B.A(0,d,0,1/0)).b
break
case 1:x=this.ay2(new A.edz())
break
default:x=null}return x},
aN(d){var x
switch(this.E.a){case 0:x=this.bY(new B.A(0,d,0,1/0)).b
break
case 1:x=this.bY(E.eN).b
break
default:x=null}return x},
ay2(d){var x,w=this.Y$,v=B.a4(this).k("aq.1"),u=0
while(w!=null){u=Math.max(u,B.eU(d.$1(w)))
x=w.b
x.toString
w=v.a(x).a7$}return u},
i_(d){return this.tC(d)},
bv(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aFi(y.a.a(B.J.prototype.gZ.call(a5)),new A.edB(),new A.edC())
a5.fy=a6.c
x=a5.E===C.H
w=x?a5.gF().a:a5.gF().b
v=x?a5.gF().b:a5.gF().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.jKJ(a5.ae,u,t.length)
r=s.a
q=s.b
for(p=y.x,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.U
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.jKJ(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gacV()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gacU()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.t(a2,a4):new B.t(a4,a2)
d+=a1.b}n+=l.c}},
cO(d,e){return this.hA(d,e)},
M(d,e){return this.hm(d,e)}}
A.fLn.prototype={}
A.cEh.prototype={}
A.bpM.prototype={
c81(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.cJi.prototype={
aE(d){var x,w,v
this.dF(d)
x=this.Y$
for(w=y.x;x!=null;){x.aE(d)
v=x.b
v.toString
x=w.a(v).a7$}},
an(){var x,w,v
this.dA()
x=this.Y$
for(w=y.x;x!=null;){x.an()
v=x.b
v.toString
x=w.a(v).a7$}}}
A.cJj.prototype={}
var z=a.updateTypes(["q(q)","D(z,A,K)"])
A.edx.prototype={
$1(d){return Math.max(0,d)},
$S:5}
A.edw.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:25}
A.edy.prototype={
$2(d,e){return d.a0(C.aB,e,d.gc9())},
$S:43}
A.edA.prototype={
$1(d){return d.a0(C.aY,1/0,d.gb5())},
$S:35}
A.edz.prototype={
$1(d){return d.a0(C.b9,1/0,d.gbg())},
$S:35}
A.edC.prototype={
$2(d,e){d.bn(e,!0)
return d.gF()},
$S:43}
A.edB.prototype={
$3(d,e,f){return A.kg1(d)},
$S:1393};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.b47.prototype,"gbmA",0,3,null,["$3"],["bmB"],1,0,0)
w(v,"gb5","aV",0)
w(v,"gaw","aK",0)
w(v,"gbg","aI",0)
w(v,"gbc","aN",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bZt,B.dc)
v(A.FX,B.dx)
v(A.cJi,B.z)
v(A.cJj,A.cJi)
v(A.b47,A.cJj)
u(B.ck,[A.edx,A.edw,A.edA,A.edz,A.edB])
u(B.d8,[A.edy,A.edC])
u(B.a0,[A.fLn,A.cEh,A.bpM])
x(A.cJi,B.aq)
w(A.cJj,B.bb)})()
B.bP(b.typeUniverse,JSON.parse('{"FX":{"dx":["z"],"dM":[],"eK":["z"],"el":[]},"bZt":{"dc":[],"aV":[],"b":[]},"b47":{"bb":["z","FX"],"z":[],"aq":["z","FX"],"J":[],"aW":[],"aq.1":"FX","bb.1":"FX","bb.0":"z","aq.0":"z"}}'))
var y={a:B.G("A"),x:B.G("FX"),v:B.G("p<cEh>"),B:B.G("p<bpM>"),h:B.G("p<q>"),b:B.G("t")}};
(a=>{a["C5+e/Jg6niBjOU66f20IXuL+oDM="]=a.current})($__dart_deferred_initializers__);