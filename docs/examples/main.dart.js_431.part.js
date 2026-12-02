((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,F,D,A={
h6(d,e,f,g){return new A.cbN(g,f,e,d,null)},
l47(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.N;;x=t){v={}
if(x instanceof F.wE){u=x.gJA()
if(u==null){v=d.fy
if(v==null)v=B.O(B.bV(r+B.aR(d).G(0)+"#"+B.cL(d)))
v=new B.F(0,0,0+v.a,0+v.b)}else v=u.ci(w)
return v}v.a=null
v.b=0
x.dD(new A.hOg(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.O(B.bV(r+B.aR(d).G(0)+"#"+B.cL(d)))
return new B.F(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.dP){v=s.a
w=new B.r(w.a+v.a,w.b+v.b)}}},
ktd(d,e,f){var x
switch(d.a){case 0:x=C.tX
break
case 1:x=new B.B(e,0)
break
case 2:x=new B.B(e/2,0)
break
case 3:x=f>1?new B.B(0,e/(f-1)):C.tX
break
case 4:if(f>0){x=e/f
x=new B.B(x/2,x)}else x=C.tX
break
case 5:if(f>0){x=e/(f+1)
x=new B.B(x,x)}else x=C.tX
break
default:x=null}return x},
cbN:function cbN(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
Ne:function Ne(d,e,f){this.dq$=d
this.ac$=e
this.a=f},
aV5:function aV5(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.E=d
_.Y=e
_.a5=f
_.ad=g
_.aj=h
_.aF=i
_.aC=j
_.S=k
_.cn$=l
_.a3$=m
_.bw$=n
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
hOh:function hOh(){},
hOg:function hOg(d){this.a=d},
hOi:function hOi(){},
hOk:function hOk(){},
hOj:function hOj(){},
hOm:function hOm(){},
hOl:function hOl(){},
hcC:function hcC(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
cU5:function cU5(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
bC4:function bC4(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
dmk:function dmk(){},
dml:function dml(){}}
B=c[0]
C=c[2]
E=c[411]
F=c[302]
D=c[327]
A=a.updateHolder(c[297],A)
A.cbN.prototype={
aI(d){var x=B.cU(d)
x=new A.aV5(C.M,D.a_,this.r,D.a_,this.x,this.y,x,C.e,0,null,null,new B.b9(),B.aT())
x.aH()
x.F(0,null)
return x},
aW(d,e){var x
y.l.a(e)
e.shG(C.M)
e.si0(D.a_)
e.snE(this.r)
e.saw7(D.a_)
e.sDj(this.x)
e.sarO(this.y)
x=B.cU(d)
e.sbO(x)
e.sawJ(C.e)}}
A.Ne.prototype={}
A.aV5.prototype={
shG(d){if(this.E===d)return
this.E=d
this.ae()},
si0(d){if(this.Y===d)return
this.Y=d
this.ae()},
snE(d){if(this.a5===d)return
this.a5=d
this.ae()},
saw7(d){if(this.ad===d)return
this.ad=d
this.ae()},
sDj(d){if(this.aj===d)return
this.aj=d
this.ae()},
sarO(d){if(this.aF===d)return
this.aF=d
this.ae()},
sbO(d){if(this.aC==d)return
this.aC=d
this.ae()},
sawJ(d){if(this.S===d)return
this.S=d
this.ae()},
gagG(){switch(this.E.a){case 0:var x=this.aC===C.J
break
case 1:x=this.S===C.jw
break
default:x=null}return x},
gagF(){switch(this.E.a){case 0:var x=this.S===C.jw
break
case 1:x=this.aC===C.J
break
default:x=null}return x},
eW(d){if(!(d.b instanceof A.Ne))d.b=new A.Ne(null,null,C.N)},
bTn(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.E.a){case 0:x=new B.dy([o,m,n,l])
break
case 1:x=new B.dy([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.hOh()
s=x.$1(p.gagG()?v:w)
r=x.$1(p.gagG()?w:v)
q=x.$1(p.gagF()?t:u)
return new B.dy([s,r,q,x.$1(p.gagF()?u:t)])},
buD(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof F.wE){w=x.H$
if(w==null)break
v=w.gcr()
u=C.aF.du(w.dy,e,v)
t=y.b.a(f.b2(0,u))
s=x.a9.X(x.aq).le(t)
v=s.a
r=s.b
return new B.F(v,r,v+u.a,r+u.b)}if(!(x instanceof B.js)||x.H$==null)break
v=x.H$
v.toString}return new B.F(0,0,0+f.a,0+f.b)},
aKA(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.E===C.M,i=j?new B.E(0,a2.b,0,1/0):new B.E(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.bC4(B.a([],f)),d=k.a3$,a0=B.a5(k).k("as.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.bTn(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.a5
q=C.d.gbc(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.bC4(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.a5
q=C.d.gbc(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.cU5(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ac$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.J)(g),++p)g[p].ckg(k.aF)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.aj-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.hcC(g,o,a2.aJ(j?new B.z(n,m):new B.z(m,n)),m)},
ca(d){return this.aKA(d,this.gbuC(),new A.hOi()).c},
b3(d){var x
switch(this.E.a){case 0:x=this.aCY(new A.hOk())
break
case 1:x=this.ca(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aV(d){var x
switch(this.E.a){case 0:x=this.ca(E.bJ).a
break
case 1:x=this.ca(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aS(d){var x
switch(this.E.a){case 0:x=this.ca(new B.E(0,d,0,1/0)).b
break
case 1:x=this.aCY(new A.hOj())
break
default:x=null}return x},
aX(d){var x
switch(this.E.a){case 0:x=this.ca(new B.E(0,d,0,1/0)).b
break
case 1:x=this.ca(E.bJ).b
break
default:x=null}return x},
aCY(d){var x,w=this.a3$,v=B.a5(this).k("as.1"),u=0
while(w!=null){u=Math.max(u,B.eO(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ac$}return u},
iA(d){return this.tT(d)},
bE(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aKA(y.a.a(B.M.prototype.ga4.call(a5)),new A.hOl(),new A.hOm())
a5.fy=a6.c
x=a5.E===C.M
w=x?a5.gJ().a:a5.gJ().b
v=x?a5.gJ().b:a5.gJ().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.ktd(a5.ad,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.ktd(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gagG()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gagF()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.r(a2,a4):new B.r(a4,a2)
d+=a1.b}n+=l.c}},
d4(d,e){return this.i1(d,e)},
U(d,e){return this.hT(d,e)}}
A.hcC.prototype={}
A.cU5.prototype={}
A.bC4.prototype={
ckg(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.dmk.prototype={
aR(d){var x,w,v
this.dK(d)
x=this.a3$
for(w=y.B;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ac$}},
aw(){var x,w,v
this.dJ()
x=this.a3$
for(w=y.B;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ac$}}}
A.dml.prototype={}
var z=a.updateTypes(["q(q)","F(C,E,z)"])
A.hOh.prototype={
$1(d){return Math.max(0,d)},
$S:4}
A.hOg.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:25}
A.hOi.prototype={
$2(d,e){return d.a8(C.aF,e,d.gcr())},
$S:44}
A.hOk.prototype={
$1(d){return d.a8(C.b_,1/0,d.gbe())},
$S:35}
A.hOj.prototype={
$1(d){return d.a8(C.bb,1/0,d.gbq())},
$S:35}
A.hOm.prototype={
$2(d,e){d.bz(e,!0)
return d.gJ()},
$S:44}
A.hOl.prototype={
$3(d,e,f){return A.l47(d)},
$S:1443};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.aV5.prototype,"gbuC",0,3,null,["$3"],["buD"],1,0,0)
w(v,"gbe","b3",0)
w(v,"gaG","aV",0)
w(v,"gbq","aS",0)
w(v,"gbh","aX",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cbN,B.dp)
v(A.Ne,B.dD)
v(A.dmk,B.C)
v(A.dml,A.dmk)
v(A.aV5,A.dml)
u(B.cO,[A.hOh,A.hOg,A.hOk,A.hOj,A.hOl])
u(B.dq,[A.hOi,A.hOm])
u(B.U,[A.hcC,A.cU5,A.bC4])
x(A.dmk,B.as)
w(A.dml,B.bj)})()
B.ck(b.typeUniverse,JSON.parse('{"Ne":{"dD":["C"],"dP":[],"eW":["C"],"eq":[]},"cbN":{"dp":[],"aY":[],"b":[]},"aV5":{"bj":["C","Ne"],"C":[],"as":["C","Ne"],"M":[],"b_":[],"as.1":"Ne","bj.1":"Ne","bj.0":"C","as.0":"C"}}'))
var y={a:B.H("E"),v:B.H("o<cU5>"),o:B.H("o<bC4>"),h:B.H("o<q>"),b:B.H("r"),B:B.H("Ne"),l:B.H("aV5")}};
(a=>{a["G+MPYAfEHZODY+yT1Z2UR196jFc="]=a.current})($__dart_deferred_initializers__);