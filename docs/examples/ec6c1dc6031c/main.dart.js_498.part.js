((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
i3(d,e,f,g,h,i){return new A.bkn(g,d,i,h,f,e,null)},
q9U(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.H;;x=t){v={}
if(x instanceof E.Ej){u=x.gYo()
if(u==null){v=d.fy
if(v==null)v=B.N(B.cs(r+B.b8(d).N(0)+"#"+B.db(d)))
v=new B.y(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.e9(new A.la5(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.N(B.cs(r+B.b8(d).N(0)+"#"+B.db(d)))
return new B.y(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.ed){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
plp(d,e,f){var x
switch(d.a){case 0:x=C.pJ
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.pJ
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.pJ
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.pJ
break
default:x=null}return x},
bkn:function bkn(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
ZE:function ZE(d,e,f){this.dD$=d
this.ad$=e
this.a=f},
bym:function bym(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.M=d
_.Y=e
_.V=f
_.ai=g
_.au=h
_.aH=i
_.aQ=j
_.ba=k
_.ct$=l
_.a3$=m
_.bh$=n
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
la6:function la6(){},
la5:function la5(d){this.a=d},
la7:function la7(){},
la9:function la9(){},
la8:function la8(){},
lab:function lab(){},
laa:function laa(){},
k6C:function k6C(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
e9h:function e9h(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cv8:function cv8(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
ePD:function ePD(){},
ePE:function ePE(){}},E,D
B=c[0]
C=c[2]
A=a.updateHolder(c[327],A)
E=c[363]
D=c[403]
A.bkn.prototype={
aJ(d){var x=this,w=null,v=B.dE(d),u=new B.ay(w,y.F)
u.aq(w,y.d)
u=new A.bym(x.e,x.f,x.r,D.D,x.x,x.y,v,C.c,0,w,w,new B.b5(),u)
u.aI()
u.D(0,w)
return u},
aY(d,e){var x,w=this
y.l.a(e)
e.shy(w.e)
e.sj9(w.f)
e.spF(w.r)
e.saOV(D.D)
e.sRr(w.x)
e.saJ9(w.y)
x=B.dE(d)
e.sc0(x)
e.saPF(C.c)}}
A.ZE.prototype={}
A.bym.prototype={
shy(d){if(this.M===d)return
this.M=d
this.ae()},
sj9(d){if(this.Y===d)return
this.Y=d
this.ae()},
spF(d){if(this.V===d)return
this.V=d
this.ae()},
saOV(d){if(this.ai===d)return
this.ai=d
this.ae()},
sRr(d){if(this.au===d)return
this.au=d
this.ae()},
saJ9(d){if(this.aH===d)return
this.aH=d
this.ae()},
sc0(d){if(this.aQ==d)return
this.aQ=d
this.ae()},
saPF(d){if(this.ba===d)return
this.ba=d
this.ae()},
gav6(){switch(this.M.a){case 0:var x=this.aQ===C.C
break
case 1:x=this.ba===C.iv
break
default:x=null}return x},
gav5(){switch(this.M.a){case 0:var x=this.ba===C.iv
break
case 1:x=this.aQ===C.C
break
default:x=null}return x},
eB(d){if(!(d.b instanceof A.ZE))d.b=new A.ZE(null,null,C.H)},
cxH(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.M.a){case 0:x=new B.d1([o,m,n,l])
break
case 1:x=new B.d1([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.la6()
s=x.$1(p.gav6()?v:w)
r=x.$1(p.gav6()?w:v)
q=x.$1(p.gav5()?t:u)
return new B.d1([s,r,q,x.$1(p.gav5()?u:t)])},
c36(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.Ej){w=x.A$
if(w==null)break
v=w.gc3()
u=C.aE.e1(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.a5.a4(x.ak).nf(t)
v=s.a
r=s.b
return new B.y(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jU)||x.A$==null)break
v=x.A$
v.toString}return new B.y(0,0,0+f.a,0+f.b)},
b61(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.M===C.w,i=j?new B.A(0,a2.b,0,1/0):new B.A(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cv8(B.a([],f)),d=k.a3$,a0=B.as(k).m("aA.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.cxH(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cv8(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.V
q=C.d.gb1(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.e9h(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ad$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.B)(g),++p)g[p].d6B(k.aH)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.au-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.k6C(g,o,a2.aK(j?new B.D(n,m):new B.D(m,n)),m)},
c7(d){return this.b61(d,this.gc35(),new A.la7()).c},
b5(d){var x
switch(this.M.a){case 0:x=this.aWX(new A.la9())
break
case 1:x=this.c7(new B.A(0,1/0,0,d)).a
break
default:x=null}return x},
b0(d){var x
switch(this.M.a){case 0:x=this.c7(D.cf).a
break
case 1:x=this.c7(new B.A(0,1/0,0,d)).a
break
default:x=null}return x},
aV(d){var x
switch(this.M.a){case 0:x=this.c7(new B.A(0,d,0,1/0)).b
break
case 1:x=this.aWX(new A.la8())
break
default:x=null}return x},
b_(d){var x
switch(this.M.a){case 0:x=this.c7(new B.A(0,d,0,1/0)).b
break
case 1:x=this.c7(D.cf).b
break
default:x=null}return x},
aWX(d){var x,w=this.a3$,v=B.as(this).m("aA.1"),u=0
while(w!=null){u=Math.max(u,B.eX(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ad$}return u},
hR(d){return this.wb(d)},
bw(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.b61(y.a.a(B.Q.prototype.ga6.call(a5)),new A.laa(),new A.lab())
a5.fy=a6.c
x=a5.M===C.w
w=x?a5.gJ().a:a5.gJ().b
v=x?a5.gJ().b:a5.gJ().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.plp(a5.ai,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.plp(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gav6()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gav5()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cI(d,e){return this.i3(d,e)},
K(d,e){return this.hx(d,e)}}
A.k6C.prototype={}
A.e9h.prototype={}
A.cv8.prototype={
d6B(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.ePD.prototype={
aZ(d){var x,w,v
this.dO(d)
x=this.a3$
for(w=y.B;x!=null;){x.aZ(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dP()
x=this.a3$
for(w=y.B;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.ePE.prototype={}
var z=a.updateTypes(["q(q)","y(H,A,D)"])
A.la6.prototype={
$1(d){return Math.max(0,d)},
$S:6}
A.la5.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:33}
A.la7.prototype={
$2(d,e){return d.Z(C.aE,e,d.gc3())},
$S:50}
A.la9.prototype={
$1(d){return d.Z(C.aU,1/0,d.gb6())},
$S:31}
A.la8.prototype={
$1(d){return d.Z(C.bh,1/0,d.gbf())},
$S:31}
A.lab.prototype={
$2(d,e){d.bn(e,!0)
return d.gJ()},
$S:50}
A.laa.prototype={
$3(d,e,f){return A.q9U(d)},
$S:1802};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bym.prototype,"gc35",0,3,null,["$3"],["c36"],1,0,0)
w(v,"gb6","b5",0)
w(v,"gaE","b0",0)
w(v,"gbf","aV",0)
w(v,"gbd","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bkn,B.ds)
v(A.ZE,B.dS)
v(A.ePD,B.H)
v(A.ePE,A.ePD)
v(A.bym,A.ePE)
u(B.d7,[A.la6,A.la5,A.la9,A.la8,A.laa])
u(B.dX,[A.la7,A.lab])
u(B.a8,[A.k6C,A.e9h,A.cv8])
x(A.ePD,B.aA)
w(A.ePE,B.bj)})()
B.cw(b.typeUniverse,JSON.parse('{"bkn":{"ds":[],"aR":[],"b":[]},"ZE":{"dS":["H"],"ed":[],"fd":["H"],"eQ":[]},"bym":{"bj":["H","ZE"],"H":[],"aA":["H","ZE"],"Q":[],"aU":[],"aA.1":"ZE","bj.1":"ZE","bj.0":"H","aA.0":"H"}}'))
var y={a:B.M("A"),d:B.M("cH"),v:B.M("o<e9h>"),o:B.M("o<cv8>"),h:B.M("o<q>"),F:B.M("ay<cH>"),b:B.M("p"),B:B.M("ZE"),l:B.M("bym")}};
(a=>{a["vag7Rn3oNyv724MZ57JKfSjRWF8="]=a.current})($__dart_deferred_initializers__);