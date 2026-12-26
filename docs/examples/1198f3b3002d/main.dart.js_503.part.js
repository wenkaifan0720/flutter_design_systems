((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
id(d,e,f,g,h,i){return new A.bnj(g,d,i,h,f,e,null)},
qyX(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.F;;x=t){v={}
if(x instanceof E.F2){u=x.ga01()
if(u==null){v=d.fy
if(v==null)v=B.O(B.ce(r+B.b2(d).O(0)+"#"+B.d4(d)))
v=new B.w(0,0,0+v.a,0+v.b)}else v=u.bN(w)
return v}v.a=null
v.b=0
x.dW(new A.lsR(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.O(B.ce(r+B.b2(d).O(0)+"#"+B.d4(d)))
return new B.w(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e1){v=s.a
w=new B.q(w.a+v.a,w.b+v.b)}}},
pIA(d,e,f){var x
switch(d.a){case 0:x=C.pv
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pv
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pv
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pv
break
default:x=null}return x},
bnj:function bnj(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a05:function a05(d,e,f){this.dE$=d
this.ad$=e
this.a=f},
bC5:function bC5(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.I=d
_.X=e
_.V=f
_.ae=g
_.ao=h
_.aJ=i
_.aM=j
_.b7=k
_.ct$=l
_.a2$=m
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
lsS:function lsS(){},
lsR:function lsR(d){this.a=d},
lsT:function lsT(){},
lsV:function lsV(){},
lsU:function lsU(){},
lsX:function lsX(){},
lsW:function lsW(){},
kn5:function kn5(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
efP:function efP(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cAs:function cAs(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
eXd:function eXd(){},
eXe:function eXe(){}},D
B=c[0]
C=c[2]
E=c[379]
A=a.updateHolder(c[341],A)
D=c[419]
A.bnj.prototype={
aI(d){var x=this,w=null,v=B.dK(d),u=new B.au(w,y.F)
u.an(w,y.d)
u=new A.bC5(x.e,x.f,x.r,D.H,x.x,x.y,v,C.c,0,w,w,new B.b0(),u)
u.aH()
u.D(0,w)
return u},
aW(d,e){var x,w=this
y.l.a(e)
e.shF(w.e)
e.sjb(w.f)
e.soV(w.r)
e.saU3(D.H)
e.sTC(w.x)
e.saOd(w.y)
x=B.dK(d)
e.sc3(x)
e.saUR(C.c)}}
A.a05.prototype={}
A.bC5.prototype={
shF(d){if(this.I===d)return
this.I=d
this.ac()},
sjb(d){if(this.X===d)return
this.X=d
this.ac()},
soV(d){if(this.V===d)return
this.V=d
this.ac()},
saU3(d){if(this.ae===d)return
this.ae=d
this.ac()},
sTC(d){if(this.ao===d)return
this.ao=d
this.ac()},
saOd(d){if(this.aJ===d)return
this.aJ=d
this.ac()},
sc3(d){if(this.aM==d)return
this.aM=d
this.ac()},
saUR(d){if(this.b7===d)return
this.b7=d
this.ac()},
gazB(){switch(this.I.a){case 0:var x=this.aM===C.B
break
case 1:x=this.b7===C.ip
break
default:x=null}return x},
gazA(){switch(this.I.a){case 0:var x=this.b7===C.ip
break
case 1:x=this.aM===C.B
break
default:x=null}return x},
ez(d){if(!(d.b instanceof A.a05))d.b=new A.a05(null,null,C.F)},
cIs(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.I.a){case 0:x=new B.d0([o,m,n,l])
break
case 1:x=new B.d0([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.lsS()
s=x.$1(p.gazB()?v:w)
r=x.$1(p.gazB()?w:v)
q=x.$1(p.gazA()?t:u)
return new B.d0([s,r,q,x.$1(p.gazA()?u:t)])},
ccp(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.F2){w=x.v$
if(w==null)break
v=w.gbU()
u=C.aA.dV(w.dy,e,v)
t=y.b.a(f.b6(0,u))
s=x.a3.a6(x.ai).n3(t)
v=s.a
r=s.b
return new B.w(v,r,v+u.a,r+u.b)}if(!(x instanceof B.bW)||x.v$==null)break
v=x.v$
v.toString}return new B.w(0,0,0+f.a,0+f.b)},
bcj(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.I===C.w,i=j?new B.B(0,a2.b,0,1/0):new B.B(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cAs(B.a([],f)),d=k.a2$,a0=B.ao(k).m("ax.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cIs(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cAs(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.efP(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.A)(g),++p)g[p].djc(k.aJ)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ao-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.kn5(g,o,a2.aK(j?new B.D(n,m):new B.D(m,n)),m)},
c2(d){return this.bcj(d,this.gcco(),new A.lsT()).c},
b5(d){var x
switch(this.I.a){case 0:x=this.b1I(new A.lsV())
break
case 1:x=this.c2(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
b_(d){var x
switch(this.I.a){case 0:x=this.c2(D.c7).a
break
case 1:x=this.c2(new B.B(0,1/0,0,d)).a
break
default:x=null}return x},
aX(d){var x
switch(this.I.a){case 0:x=this.c2(new B.B(0,d,0,1/0)).b
break
case 1:x=this.b1I(new A.lsU())
break
default:x=null}return x},
aZ(d){var x
switch(this.I.a){case 0:x=this.c2(new B.B(0,d,0,1/0)).b
break
case 1:x=this.c2(D.c7).b
break
default:x=null}return x},
b1I(d){var x,w=this.a2$,v=B.ao(this).m("ax.1"),u=0
while(w!=null){u=Math.max(u,B.eW(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hs(d){return this.wR(d)},
br(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.bcj(y.a.a(B.P.prototype.ga5.call(a5)),new A.lsW(),new A.lsX())
a5.fy=a6.c
x=a5.I===C.w
w=x?a5.gH().a:a5.gH().b
v=x?a5.gH().b:a5.gH().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.pIA(a5.ae,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.X
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.pIA(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gazB()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gazA()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.q(a2,a4):new B.q(a4,a2)
d+=a1.b}n+=l.c}},
cF(d,e){return this.hO(d,e)},
K(d,e){return this.ht(d,e)}}
A.kn5.prototype={}
A.efP.prototype={}
A.cAs.prototype={
djc(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.eXd.prototype={
aT(d){var x,w,v
this.dK(d)
x=this.a2$
for(w=y.B;x!=null;){x.aT(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aB(){var x,w,v
this.dL()
x=this.a2$
for(w=y.B;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eXe.prototype={}
var z=a.updateTypes(["p(p)","w(H,B,D)"])
A.lsS.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.lsR.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:31}
A.lsT.prototype={
$2(d,e){return d.Z(C.aA,e,d.gbU())},
$S:50}
A.lsV.prototype={
$1(d){return d.Z(C.aR,1/0,d.gb4())},
$S:33}
A.lsU.prototype={
$1(d){return d.Z(C.bf,1/0,d.gbf())},
$S:33}
A.lsX.prototype={
$2(d,e){d.bl(e,!0)
return d.gH()},
$S:50}
A.lsW.prototype={
$3(d,e,f){return A.qyX(d)},
$S:1876};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bC5.prototype,"gcco",0,3,null,["$3"],["ccp"],1,0,0)
w(v,"gb4","b5",0)
w(v,"gaD","b_",0)
w(v,"gbf","aX",0)
w(v,"gbc","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bnj,B.dp)
v(A.a05,B.dS)
v(A.eXd,B.H)
v(A.eXe,A.eXd)
v(A.bC5,A.eXe)
u(B.d6,[A.lsS,A.lsR,A.lsV,A.lsU,A.lsW])
u(B.dQ,[A.lsT,A.lsX])
u(B.a8,[A.kn5,A.efP,A.cAs])
x(A.eXd,B.ax)
w(A.eXe,B.bg)})()
B.cs(b.typeUniverse,JSON.parse('{"bnj":{"dp":[],"aQ":[],"b":[]},"a05":{"dS":["H"],"e1":[],"fb":["H"],"eN":[]},"bC5":{"bg":["H","a05"],"H":[],"ax":["H","a05"],"P":[],"aR":[],"ax.1":"a05","bg.1":"a05","bg.0":"H","ax.0":"H"}}'))
var y={a:B.M("B"),d:B.M("cz"),v:B.M("o<efP>"),o:B.M("o<cAs>"),h:B.M("o<p>"),F:B.M("au<cz>"),b:B.M("q"),B:B.M("a05"),l:B.M("bC5")}};
(a=>{a["Xlk2voj4Dw9IeCoQPwfw9Pxjojc="]=a.current})($__dart_deferred_initializers__);