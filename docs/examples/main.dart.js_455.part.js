((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
i2(d,e,f,g){return new A.cJT(g,f,e,d,null)},
nCC(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.O;;x=t){v={}
if(x instanceof E.zZ){u=x.gTc()
if(u==null){v=d.fy
if(v==null)v=B.M(B.cq(r+B.aY(d).N(0)+"#"+B.d6(d)))
v=new B.F(0,0,0+v.a,0+v.b)}else v=u.c5(w)
return v}v.a=null
v.b=0
x.e6(new A.jx4(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.M(B.cq(r+B.aY(d).N(0)+"#"+B.d6(d)))
return new B.F(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e5){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
mVq(d,e,f){var x
switch(d.a){case 0:x=C.p6
break
case 1:x=new B.w(e,0)
break
case 2:x=new B.w(e/2,0)
break
case 3:x=f>1?new B.w(0,e/(f-1)):C.p6
break
case 4:if(f>0){x=e/f
x=new B.w(x/2,x)}else x=C.p6
break
case 5:if(f>0){x=e/(f+1)
x=new B.w(x,x)}else x=C.p6
break
default:x=null}return x},
cJT:function cJT(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
SU:function SU(d,e,f){this.dD$=d
this.ae$=e
this.a=f},
bf9:function bf9(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.J=d
_.W=e
_.U=f
_.ah=g
_.ak=h
_.aw=i
_.aG=j
_.aZ=k
_.ct$=l
_.Z$=m
_.by$=n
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
jx5:function jx5(){},
jx4:function jx4(d){this.a=d},
jx6:function jx6(){},
jx8:function jx8(){},
jx7:function jx7(){},
jxa:function jxa(){},
jx9:function jx9(){},
iLY:function iLY(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dzn:function dzn(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
c3w:function c3w(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
e8l:function e8l(){},
e8m:function e8m(){}},D
B=c[0]
C=c[2]
E=c[328]
A=a.updateHolder(c[297],A)
D=c[363]
A.cJT.prototype={
aK(d){var x=B.ds(d)
x=new A.bf9(C.x,D.L,this.r,D.L,this.x,this.y,x,C.c,0,null,null,new B.bc(),B.aS())
x.aI()
x.D(0,null)
return x},
b0(d,e){var x
y.l.a(e)
e.shV(C.x)
e.siv(D.L)
e.snL(this.r)
e.saCL(D.L)
e.sFN(this.x)
e.saxS(this.y)
x=B.ds(d)
e.sbV(x)
e.saDu(C.c)}}
A.SU.prototype={}
A.bf9.prototype={
shV(d){if(this.J===d)return
this.J=d
this.af()},
siv(d){if(this.W===d)return
this.W=d
this.af()},
snL(d){if(this.U===d)return
this.U=d
this.af()},
saCL(d){if(this.ah===d)return
this.ah=d
this.af()},
sFN(d){if(this.ak===d)return
this.ak=d
this.af()},
saxS(d){if(this.aw===d)return
this.aw=d
this.af()},
sbV(d){if(this.aG==d)return
this.aG=d
this.af()},
saDu(d){if(this.aZ===d)return
this.aZ=d
this.af()},
galF(){switch(this.J.a){case 0:var x=this.aG===C.E
break
case 1:x=this.aZ===C.jG
break
default:x=null}return x},
galE(){switch(this.J.a){case 0:var x=this.aZ===C.jG
break
case 1:x=this.aG===C.E
break
default:x=null}return x},
eR(d){if(!(d.b instanceof A.SU))d.b=new A.SU(null,null,C.O)},
c5X(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.J.a){case 0:x=new B.dD([o,m,n,l])
break
case 1:x=new B.dD([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.jx5()
s=x.$1(p.galF()?v:w)
r=x.$1(p.galF()?w:v)
q=x.$1(p.galE()?t:u)
return new B.dD([s,r,q,x.$1(p.galE()?u:t)])},
bGF(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.zZ){w=x.A$
if(w==null)break
v=w.gc2()
u=C.aD.dK(w.dy,e,v)
t=y.b.a(f.bd(0,u))
s=x.aa.Y(x.al).m9(t)
v=s.a
r=s.b
return new B.F(v,r,v+u.a,r+u.b)}if(!(x instanceof B.kg)||x.A$==null)break
v=x.A$
v.toString}return new B.F(0,0,0+f.a,0+f.b)},
aSK(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.J===C.x,i=j?new B.E(0,a2.b,0,1/0):new B.E(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.c3w(B.a([],f)),d=k.Z$,a0=B.ah(k).l("av.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.c5X(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.U
q=C.d.gb8(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.c3w(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.U
q=C.d.gb8(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.dzn(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ae$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.H)(g),++p)g[p].cAf(k.aw)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ak-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.iLY(g,o,a2.aE(j?new B.A(n,m):new B.A(m,n)),m)},
cb(d){return this.aSK(d,this.gbGE(),new A.jx6()).c},
b1(d){var x
switch(this.J.a){case 0:x=this.aK2(new A.jx8())
break
case 1:x=this.cb(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aS(d){var x
switch(this.J.a){case 0:x=this.cb(D.cg).a
break
case 1:x=this.cb(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aQ(d){var x
switch(this.J.a){case 0:x=this.cb(new B.E(0,d,0,1/0)).b
break
case 1:x=this.aK2(new A.jx7())
break
default:x=null}return x},
aX(d){var x
switch(this.J.a){case 0:x=this.cb(new B.E(0,d,0,1/0)).b
break
case 1:x=this.cb(D.cg).b
break
default:x=null}return x},
aK2(d){var x,w=this.Z$,v=B.ah(this).l("av.1"),u=0
while(w!=null){u=Math.max(u,B.f6(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ae$}return u},
i7(d){return this.uW(d)},
bC(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aSK(y.a.a(B.N.prototype.ga3.call(a5)),new A.jx9(),new A.jxa())
a5.fy=a6.c
x=a5.J===C.x
w=x?a5.gK().a:a5.gK().b
v=x?a5.gK().b:a5.gK().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.mVq(a5.ah,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.W
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.mVq(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.galF()?w-d-a1.b:d
a3=n+a1.f
a4=a5.galE()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cL(d,e){return this.hS(d,e)},
L(d,e){return this.hH(d,e)}}
A.iLY.prototype={}
A.dzn.prototype={}
A.c3w.prototype={
cAf(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.e8l.prototype={
aT(d){var x,w,v
this.dM(d)
x=this.Z$
for(w=y.B;x!=null;){x.aT(d)
v=x.b
v.toString
x=w.a(v).ae$}},
av(){var x,w,v
this.dN()
x=this.Z$
for(w=y.B;x!=null;){x.av()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.e8m.prototype={}
var z=a.updateTypes(["r(r)","F(I,E,A)"])
A.jx5.prototype={
$1(d){return Math.max(0,d)},
$S:5}
A.jx4.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.jx6.prototype={
$2(d,e){return d.a0(C.aD,e,d.gc2())},
$S:53}
A.jx8.prototype={
$1(d){return d.a0(C.b_,1/0,d.gb5())},
$S:30}
A.jx7.prototype={
$1(d){return d.a0(C.bb,1/0,d.gbh())},
$S:30}
A.jxa.prototype={
$2(d,e){d.bn(e,!0)
return d.gK()},
$S:53}
A.jx9.prototype={
$3(d,e,f){return A.nCC(d)},
$S:1573};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bf9.prototype,"gbGE",0,3,null,["$3"],["bGF"],1,0,0)
w(v,"gb5","b1",0)
w(v,"gaD","aS",0)
w(v,"gbh","aQ",0)
w(v,"gbb","aX",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cJT,B.dd)
v(A.SU,B.dK)
v(A.e8l,B.I)
v(A.e8m,A.e8l)
v(A.bf9,A.e8m)
u(B.db,[A.jx5,A.jx4,A.jx8,A.jx7,A.jx9])
u(B.dX,[A.jx6,A.jxa])
u(B.a8,[A.iLY,A.dzn,A.c3w])
x(A.e8l,B.av)
w(A.e8m,B.bh)})()
B.cy(b.typeUniverse,JSON.parse('{"SU":{"dK":["I"],"e5":[],"f0":["I"],"eF":[]},"cJT":{"dd":[],"aU":[],"b":[]},"bf9":{"bh":["I","SU"],"I":[],"av":["I","SU"],"N":[],"aZ":[],"av.1":"SU","bh.1":"SU","bh.0":"I","av.0":"I"}}'))
var y={a:B.L("E"),v:B.L("o<dzn>"),o:B.L("o<c3w>"),h:B.L("o<r>"),b:B.L("q"),B:B.L("SU"),l:B.L("bf9")}};
(a=>{a["yN3zraaPvGjs39B0mmWhtwKGXyA="]=a.current})($__dart_deferred_initializers__);