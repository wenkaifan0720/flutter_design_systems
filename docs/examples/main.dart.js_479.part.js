((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
hX(d,e,f,g,h){return new A.ba3(f,h,g,e,d,null)},
oxh(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.J;;x=t){v={}
if(x instanceof E.AX){u=x.gUw()
if(u==null){v=d.fy
if(v==null)v=B.M(B.cD(r+B.b0(d).N(0)+"#"+B.df(d)))
v=new B.y(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.e4(new A.k7Y(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.M(B.cD(r+B.b0(d).N(0)+"#"+B.df(d)))
return new B.y(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e1){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
nOe(d,e,f){var x
switch(d.a){case 0:x=C.oL
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.oL
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.oL
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.oL
break
default:x=null}return x},
ba3:function ba3(d,e,f,g,h,i){var _=this
_.e=d
_.r=e
_.x=f
_.y=g
_.c=h
_.a=i},
UU:function UU(d,e,f){this.dm$=d
this.ad$=e
this.a=f},
bny:function bny(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.L=d
_.Y=e
_.U=f
_.ah=g
_.am=h
_.aC=i
_.aK=j
_.b4=k
_.cq$=l
_.Z$=m
_.bb$=n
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
k7Z:function k7Z(){},
k7Y:function k7Y(d){this.a=d},
k8_:function k8_(){},
k81:function k81(){},
k80:function k80(){},
k83:function k83(){},
k82:function k82(){},
jk1:function jk1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dQK:function dQK(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cfy:function cfy(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
esP:function esP(){},
esQ:function esQ(){}},D
B=c[0]
C=c[2]
E=c[348]
A=a.updateHolder(c[315],A)
D=c[382]
A.ba3.prototype={
aJ(d){var x=this,w=B.dx(d)
w=new A.bny(x.e,D.L,x.r,D.L,x.x,x.y,w,C.c,0,null,null,new B.bc(),B.aR())
w.aI()
w.D(0,null)
return w},
b_(d,e){var x,w=this
y.l.a(e)
e.shi(w.e)
e.siL(D.L)
e.so7(w.r)
e.saFD(D.L)
e.sGr(w.x)
e.saAx(w.y)
x=B.dx(d)
e.sbU(x)
e.saGp(C.c)}}
A.UU.prototype={}
A.bny.prototype={
shi(d){if(this.L===d)return
this.L=d
this.af()},
siL(d){if(this.Y===d)return
this.Y=d
this.af()},
so7(d){if(this.U===d)return
this.U=d
this.af()},
saFD(d){if(this.ah===d)return
this.ah=d
this.af()},
sGr(d){if(this.am===d)return
this.am=d
this.af()},
saAx(d){if(this.aC===d)return
this.aC=d
this.af()},
sbU(d){if(this.aK==d)return
this.aK=d
this.af()},
saGp(d){if(this.b4===d)return
this.b4=d
this.af()},
ganO(){switch(this.L.a){case 0:var x=this.aK===C.D
break
case 1:x=this.b4===C.jj
break
default:x=null}return x},
ganN(){switch(this.L.a){case 0:var x=this.b4===C.jj
break
case 1:x=this.aK===C.D
break
default:x=null}return x},
ex(d){if(!(d.b instanceof A.UU))d.b=new A.UU(null,null,C.J)},
cd9(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.L.a){case 0:x=new B.dn([o,m,n,l])
break
case 1:x=new B.dn([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.k7Z()
s=x.$1(p.ganO()?v:w)
r=x.$1(p.ganO()?w:v)
q=x.$1(p.ganN()?t:u)
return new B.dn([s,r,q,x.$1(p.ganN()?u:t)])},
bMR(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.AX){w=x.A$
if(w==null)break
v=w.gc1()
u=C.aC.dQ(w.dy,e,v)
t=y.b.a(f.b9(0,u))
s=x.a8.a1(x.al).mn(t)
v=s.a
r=s.b
return new B.y(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jU)||x.A$==null)break
v=x.A$
v.toString}return new B.y(0,0,0+f.a,0+f.b)},
aWw(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.L===C.w,i=j?new B.C(0,a2.b,0,1/0):new B.C(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cfy(B.a([],f)),d=k.Z$,a0=B.ah(k).l("ax.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cd9(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.U
q=C.d.gb6(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cfy(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.U
q=C.d.gb6(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.dQK(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.H)(g),++p)g[p].cIm(k.aC)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.am-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.jk1(g,o,a2.aF(j?new B.E(n,m):new B.E(m,n)),m)},
c9(d){return this.aWw(d,this.gbMQ(),new A.k8_()).c},
b0(d){var x
switch(this.L.a){case 0:x=this.aNd(new A.k81())
break
case 1:x=this.c9(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
aU(d){var x
switch(this.L.a){case 0:x=this.c9(D.cb).a
break
case 1:x=this.c9(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
aP(d){var x
switch(this.L.a){case 0:x=this.c9(new B.C(0,d,0,1/0)).b
break
case 1:x=this.aNd(new A.k80())
break
default:x=null}return x},
aW(d){var x
switch(this.L.a){case 0:x=this.c9(new B.C(0,d,0,1/0)).b
break
case 1:x=this.c9(D.cb).b
break
default:x=null}return x},
aNd(d){var x,w=this.Z$,v=B.ah(this).l("ax.1"),u=0
while(w!=null){u=Math.max(u,B.f7(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hR(d){return this.vd(d)},
bA(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aWw(y.a.a(B.O.prototype.ga6.call(a5)),new A.k82(),new A.k83())
a5.fy=a6.c
x=a5.L===C.w
w=x?a5.gM().a:a5.gM().b
v=x?a5.gM().b:a5.gM().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.nOe(a5.ah,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.nOe(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.ganO()?w-d-a1.b:d
a3=n+a1.f
a4=a5.ganN()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cM(d,e){return this.hH(d,e)},
J(d,e){return this.hB(d,e)}}
A.jk1.prototype={}
A.dQK.prototype={}
A.cfy.prototype={
cIm(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.esP.prototype={
aS(d){var x,w,v
this.dI(d)
x=this.Z$
for(w=y.B;x!=null;){x.aS(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aw(){var x,w,v
this.dJ()
x=this.Z$
for(w=y.B;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.esQ.prototype={}
var z=a.updateTypes(["r(r)","y(I,C,E)"])
A.k7Z.prototype={
$1(d){return Math.max(0,d)},
$S:5}
A.k7Y.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.k8_.prototype={
$2(d,e){return d.a0(C.aC,e,d.gc1())},
$S:45}
A.k81.prototype={
$1(d){return d.a0(C.aU,1/0,d.gb2())},
$S:30}
A.k80.prototype={
$1(d){return d.a0(C.bd,1/0,d.gbf())},
$S:30}
A.k83.prototype={
$2(d,e){d.bl(e,!0)
return d.gM()},
$S:45}
A.k82.prototype={
$3(d,e,f){return A.oxh(d)},
$S:1616};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bny.prototype,"gbMQ",0,3,null,["$3"],["bMR"],1,0,0)
w(v,"gb2","b0",0)
w(v,"gaB","aU",0)
w(v,"gbf","aP",0)
w(v,"gba","aW",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.ba3,B.dg)
v(A.UU,B.dB)
v(A.esP,B.I)
v(A.esQ,A.esP)
v(A.bny,A.esQ)
u(B.d8,[A.k7Z,A.k7Y,A.k81,A.k80,A.k82])
u(B.dV,[A.k8_,A.k83])
u(B.a8,[A.jk1,A.dQK,A.cfy])
x(A.esP,B.ax)
w(A.esQ,B.bh)})()
B.cz(b.typeUniverse,JSON.parse('{"ba3":{"dg":[],"aT":[],"b":[]},"UU":{"dB":["I"],"e1":[],"f1":["I"],"eL":[]},"bny":{"bh":["I","UU"],"I":[],"ax":["I","UU"],"O":[],"aY":[],"ax.1":"UU","bh.1":"UU","bh.0":"I","ax.0":"I"}}'))
var y={a:B.L("C"),v:B.L("o<dQK>"),o:B.L("o<cfy>"),h:B.L("o<r>"),b:B.L("p"),B:B.L("UU"),l:B.L("bny")}};
(a=>{a["VKDMPucZ+yu/R60U/GsJLslEiu4="]=a.current})($__dart_deferred_initializers__);