((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
i3(d,e,f,g){return new A.cWC(g,f,e,d,null)},
ovS(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.J;;x=t){v={}
if(x instanceof E.AT){u=x.gUy()
if(u==null){v=d.fy
if(v==null)v=B.M(B.cB(r+B.b_(d).N(0)+"#"+B.dc(d)))
v=new B.y(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.e3(new A.k72(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.M(B.cB(r+B.b_(d).N(0)+"#"+B.dc(d)))
return new B.y(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e9){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
nMW(d,e,f){var x
switch(d.a){case 0:x=C.oJ
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.oJ
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.oJ
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.oJ
break
default:x=null}return x},
cWC:function cWC(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
UO:function UO(d,e,f){this.dH$=d
this.ae$=e
this.a=f},
bni:function bni(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.M=d
_.Y=e
_.U=f
_.ah=g
_.am=h
_.aB=i
_.aJ=j
_.b3=k
_.cA$=l
_.a3$=m
_.bA$=n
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
k73:function k73(){},
k72:function k72(d){this.a=d},
k74:function k74(){},
k76:function k76(){},
k75:function k75(){},
k78:function k78(){},
k77:function k77(){},
jj9:function jj9(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dQ9:function dQ9(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
ceT:function ceT(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
es7:function es7(){},
es8:function es8(){}},D
B=c[0]
C=c[2]
E=c[347]
A=a.updateHolder(c[308],A)
D=c[381]
A.cWC.prototype={
aK(d){var x=B.dx(d)
x=new A.bni(C.y,D.L,this.r,D.L,this.x,this.y,x,C.c,0,null,null,new B.be(),B.aT())
x.aI()
x.D(0,null)
return x},
b_(d,e){var x
y.l.a(e)
e.si0(C.y)
e.siM(D.L)
e.so3(this.r)
e.saFy(D.L)
e.sGz(this.x)
e.saAr(this.y)
x=B.dx(d)
e.sbU(x)
e.saGk(C.c)}}
A.UO.prototype={}
A.bni.prototype={
si0(d){if(this.M===d)return
this.M=d
this.ag()},
siM(d){if(this.Y===d)return
this.Y=d
this.ag()},
so3(d){if(this.U===d)return
this.U=d
this.ag()},
saFy(d){if(this.ah===d)return
this.ah=d
this.ag()},
sGz(d){if(this.am===d)return
this.am=d
this.ag()},
saAr(d){if(this.aB===d)return
this.aB=d
this.ag()},
sbU(d){if(this.aJ==d)return
this.aJ=d
this.ag()},
saGk(d){if(this.b3===d)return
this.b3=d
this.ag()},
ganQ(){switch(this.M.a){case 0:var x=this.aJ===C.D
break
case 1:x=this.b3===C.ji
break
default:x=null}return x},
ganP(){switch(this.M.a){case 0:var x=this.b3===C.ji
break
case 1:x=this.aJ===C.D
break
default:x=null}return x},
eR(d){if(!(d.b instanceof A.UO))d.b=new A.UO(null,null,C.J)},
ccZ(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.M.a){case 0:x=new B.dk([o,m,n,l])
break
case 1:x=new B.dk([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.k73()
s=x.$1(p.ganQ()?v:w)
r=x.$1(p.ganQ()?w:v)
q=x.$1(p.ganP()?t:u)
return new B.dk([s,r,q,x.$1(p.ganP()?u:t)])},
bMI(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.AT){w=x.A$
if(w==null)break
v=w.gc5()
u=C.aE.dP(w.dy,e,v)
t=y.b.a(f.b9(0,u))
s=x.a8.a_(x.ak).mj(t)
v=s.a
r=s.b
return new B.y(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jU)||x.A$==null)break
v=x.A$
v.toString}return new B.y(0,0,0+f.a,0+f.b)},
aWo(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.M===C.y,i=j?new B.D(0,a2.b,0,1/0):new B.D(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.ceT(B.a([],f)),d=k.a3$,a0=B.ah(k).l("ay.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.ccZ(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.U
q=C.d.gb5(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.ceT(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.U
q=C.d.gb5(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.dQ9(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ae$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.H)(g),++p)g[p].cI5(k.aB)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.am-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.jj9(g,o,a2.aG(j?new B.E(n,m):new B.E(m,n)),m)},
ce(d){return this.aWo(d,this.gbMH(),new A.k74()).c},
b1(d){var x
switch(this.M.a){case 0:x=this.aN7(new A.k76())
break
case 1:x=this.ce(new B.D(0,1/0,0,d)).a
break
default:x=null}return x},
aV(d){var x
switch(this.M.a){case 0:x=this.ce(D.cq).a
break
case 1:x=this.ce(new B.D(0,1/0,0,d)).a
break
default:x=null}return x},
aT(d){var x
switch(this.M.a){case 0:x=this.ce(new B.D(0,d,0,1/0)).b
break
case 1:x=this.aN7(new A.k75())
break
default:x=null}return x},
aZ(d){var x
switch(this.M.a){case 0:x=this.ce(new B.D(0,d,0,1/0)).b
break
case 1:x=this.ce(D.cq).b
break
default:x=null}return x},
aN7(d){var x,w=this.a3$,v=B.ah(this).l("ay.1"),u=0
while(w!=null){u=Math.max(u,B.f9(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ae$}return u},
ia(d){return this.vb(d)},
bB(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aWo(y.a.a(B.O.prototype.ga6.call(a5)),new A.k77(),new A.k78())
a5.fy=a6.c
x=a5.M===C.y
w=x?a5.gL().a:a5.gL().b
v=x?a5.gL().b:a5.gL().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.nMW(a5.ah,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.nMW(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.ganQ()?w-d-a1.b:d
a3=n+a1.f
a4=a5.ganP()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cM(d,e){return this.i_(d,e)},
J(d,e){return this.hO(d,e)}}
A.jj9.prototype={}
A.dQ9.prototype={}
A.ceT.prototype={
cI5(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.es7.prototype={
aU(d){var x,w,v
this.dM(d)
x=this.a3$
for(w=y.B;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dN()
x=this.a3$
for(w=y.B;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.es8.prototype={}
var z=a.updateTypes(["r(r)","y(I,D,E)"])
A.k73.prototype={
$1(d){return Math.max(0,d)},
$S:5}
A.k72.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.k74.prototype={
$2(d,e){return d.a2(C.aE,e,d.gc5())},
$S:52}
A.k76.prototype={
$1(d){return d.a2(C.aZ,1/0,d.gb8())},
$S:30}
A.k75.prototype={
$1(d){return d.a2(C.bc,1/0,d.gbe())},
$S:30}
A.k78.prototype={
$2(d,e){d.bo(e,!0)
return d.gL()},
$S:52}
A.k77.prototype={
$3(d,e,f){return A.ovS(d)},
$S:1615};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bni.prototype,"gbMH",0,3,null,["$3"],["bMI"],1,0,0)
w(v,"gb8","b1",0)
w(v,"gaF","aV",0)
w(v,"gbe","aT",0)
w(v,"gbb","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cWC,B.dj)
v(A.UO,B.dO)
v(A.es7,B.I)
v(A.es8,A.es7)
v(A.bni,A.es8)
u(B.d7,[A.k73,A.k72,A.k76,A.k75,A.k77])
u(B.dV,[A.k74,A.k78])
u(B.a8,[A.jj9,A.dQ9,A.ceT])
x(A.es7,B.ay)
w(A.es8,B.bj)})()
B.cy(b.typeUniverse,JSON.parse('{"UO":{"dO":["I"],"e9":[],"fc":["I"],"eU":[]},"cWC":{"dj":[],"aU":[],"b":[]},"bni":{"bj":["I","UO"],"I":[],"ay":["I","UO"],"O":[],"aY":[],"ay.1":"UO","bj.1":"UO","bj.0":"I","ay.0":"I"}}'))
var y={a:B.L("D"),v:B.L("o<dQ9>"),o:B.L("o<ceT>"),h:B.L("o<r>"),b:B.L("p"),B:B.L("UO"),l:B.L("bni")}};
(a=>{a["yc+aTXBF81mwvHsgz3qxEwNrCu4="]=a.current})($__dart_deferred_initializers__);