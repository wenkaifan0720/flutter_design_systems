((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,E,F,A={
h0(d,e,f,g){return new A.chZ(g,f,e,d,null)},
lx3(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.N;;x=t){v={}
if(x instanceof F.xe){u=x.gQb()
if(u==null){v=d.fy
if(v==null)v=B.Q(B.c9(r+B.aS(d).I(0)+"#"+B.cR(d)))
v=new B.F(0,0,0+v.a,0+v.b)}else v=u.cn(w)
return v}v.a=null
v.b=0
x.dN(new A.i6r(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.Q(B.c9(r+B.aS(d).I(0)+"#"+B.cR(d)))
return new B.F(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.dU){v=s.a
w=new B.r(w.a+v.a,w.b+v.b)}}},
kUY(d,e,f){var x
switch(d.a){case 0:x=C.t_
break
case 1:x=new B.B(e,0)
break
case 2:x=new B.B(e/2,0)
break
case 3:x=f>1?new B.B(0,e/(f-1)):C.t_
break
case 4:if(f>0){x=e/f
x=new B.B(x/2,x)}else x=C.t_
break
case 5:if(f>0){x=e/(f+1)
x=new B.B(x,x)}else x=C.t_
break
default:x=null}return x},
chZ:function chZ(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
Oc:function Oc(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aYm:function aYm(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.G=d
_.X=e
_.a6=f
_.af=g
_.am=h
_.aF=i
_.aE=j
_.U=k
_.ck$=l
_.a2$=m
_.bu$=n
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
i6s:function i6s(){},
i6r:function i6r(d){this.a=d},
i6t:function i6t(){},
i6v:function i6v(){},
i6u:function i6u(){},
i6x:function i6x(){},
i6w:function i6w(){},
hut:function hut(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
d1t:function d1t(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
bGD:function bGD(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
dvV:function dvV(){},
dvW:function dvW(){}}
B=c[0]
C=c[2]
D=c[334]
E=c[420]
F=c[307]
A=a.updateHolder(c[292],A)
A.chZ.prototype={
aK(d){var x=B.d_(d)
x=new A.aYm(C.M,D.a_,this.r,D.a_,this.x,this.y,x,C.d,0,null,null,new B.bb(),B.aW())
x.aI()
x.F(0,null)
return x},
aZ(d,e){var x
y.l.a(e)
e.shY(C.M)
e.si1(D.a_)
e.snR(this.r)
e.sawu(D.a_)
e.sDA(this.x)
e.sas9(this.y)
x=B.d_(d)
e.sbM(x)
e.saxa(C.d)}}
A.Oc.prototype={}
A.aYm.prototype={
shY(d){if(this.G===d)return
this.G=d
this.ag()},
si1(d){if(this.X===d)return
this.X=d
this.ag()},
snR(d){if(this.a6===d)return
this.a6=d
this.ag()},
sawu(d){if(this.af===d)return
this.af=d
this.ag()},
sDA(d){if(this.am===d)return
this.am=d
this.ag()},
sas9(d){if(this.aF===d)return
this.aF=d
this.ag()},
sbM(d){if(this.aE==d)return
this.aE=d
this.ag()},
saxa(d){if(this.U===d)return
this.U=d
this.ag()},
gagV(){switch(this.G.a){case 0:var x=this.aE===C.I
break
case 1:x=this.U===C.jp
break
default:x=null}return x},
gagU(){switch(this.G.a){case 0:var x=this.U===C.jp
break
case 1:x=this.aE===C.I
break
default:x=null}return x},
eR(d){if(!(d.b instanceof A.Oc))d.b=new A.Oc(null,null,C.N)},
bUm(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.G.a){case 0:x=new B.dD([o,m,n,l])
break
case 1:x=new B.dD([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.i6s()
s=x.$1(p.gagV()?v:w)
r=x.$1(p.gagV()?w:v)
q=x.$1(p.gagU()?t:u)
return new B.dD([s,r,q,x.$1(p.gagU()?u:t)])},
bvr(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof F.xe){w=x.H$
if(w==null)break
v=w.gcl()
u=C.aG.dI(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.aa.Y(x.ar).lg(t)
v=s.a
r=s.b
return new B.F(v,r,v+u.a,r+u.b)}if(!(x instanceof B.k0)||x.H$==null)break
v=x.H$
v.toString}return new B.F(0,0,0+f.a,0+f.b)},
aLh(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.G===C.M,i=j?new B.E(0,a2.b,0,1/0):new B.E(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.bGD(B.a([],f)),d=k.a2$,a0=B.a8(k).k("as.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.bUm(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.a6
q=C.e.gb9(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.bGD(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.a6
q=C.e.gb9(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.d1t(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ae$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.J)(g),++p)g[p].clo(k.aF)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.am-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.hut(g,o,a2.aJ(j?new B.y(n,m):new B.y(m,n)),m)},
cg(d){return this.aLh(d,this.gbvq(),new A.i6t()).c},
b4(d){var x
switch(this.G.a){case 0:x=this.aDn(new A.i6v())
break
case 1:x=this.cg(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aY(d){var x
switch(this.G.a){case 0:x=this.cg(E.c1).a
break
case 1:x=this.cg(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aX(d){var x
switch(this.G.a){case 0:x=this.cg(new B.E(0,d,0,1/0)).b
break
case 1:x=this.aDn(new A.i6u())
break
default:x=null}return x},
b0(d){var x
switch(this.G.a){case 0:x=this.cg(new B.E(0,d,0,1/0)).b
break
case 1:x=this.cg(E.c1).b
break
default:x=null}return x},
aDn(d){var x,w=this.a2$,v=B.a8(this).k("as.1"),u=0
while(w!=null){u=Math.max(u,B.eL(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ae$}return u},
iw(d){return this.ug(d)},
bG(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aLh(y.a.a(B.M.prototype.ga4.call(a5)),new A.i6w(),new A.i6x())
a5.fy=a6.c
x=a5.G===C.M
w=x?a5.gJ().a:a5.gJ().b
v=x?a5.gJ().b:a5.gJ().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.kUY(a5.af,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.X
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.kUY(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gagV()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gagU()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.r(a2,a4):new B.r(a4,a2)
d+=a1.b}n+=l.c}},
d0(d,e){return this.hX(d,e)},
T(d,e){return this.hR(d,e)}}
A.hut.prototype={}
A.d1t.prototype={}
A.bGD.prototype={
clo(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.dvV.prototype={
aS(d){var x,w,v
this.dS(d)
x=this.a2$
for(w=y.B;x!=null;){x.aS(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dT()
x=this.a2$
for(w=y.B;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.dvW.prototype={}
var z=a.updateTypes(["q(q)","F(D,E,y)"])
A.i6s.prototype={
$1(d){return Math.max(0,d)},
$S:4}
A.i6r.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:28}
A.i6t.prototype={
$2(d,e){return d.a9(C.aG,e,d.gcl())},
$S:46}
A.i6v.prototype={
$1(d){return d.a9(C.b3,1/0,d.gbc())},
$S:34}
A.i6u.prototype={
$1(d){return d.a9(C.bd,1/0,d.gbr())},
$S:34}
A.i6x.prototype={
$2(d,e){d.bB(e,!0)
return d.gJ()},
$S:46}
A.i6w.prototype={
$3(d,e,f){return A.lx3(d)},
$S:1434};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.aYm.prototype,"gbvq",0,3,null,["$3"],["bvr"],1,0,0)
w(v,"gbc","b4",0)
w(v,"gaH","aY",0)
w(v,"gbr","aX",0)
w(v,"gbi","b0",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.chZ,B.dr)
v(A.Oc,B.dG)
v(A.dvV,B.D)
v(A.dvW,A.dvV)
v(A.aYm,A.dvW)
u(B.cW,[A.i6s,A.i6r,A.i6v,A.i6u,A.i6w])
u(B.dF,[A.i6t,A.i6x])
u(B.a_,[A.hut,A.d1t,A.bGD])
x(A.dvV,B.as)
w(A.dvW,B.bh)})()
B.cm(b.typeUniverse,JSON.parse('{"Oc":{"dG":["D"],"dU":[],"eV":["D"],"eu":[]},"chZ":{"dr":[],"aZ":[],"b":[]},"aYm":{"bh":["D","Oc"],"D":[],"as":["D","Oc"],"M":[],"b1":[],"as.1":"Oc","bh.1":"Oc","bh.0":"D","as.0":"D"}}'))
var y={a:B.K("E"),v:B.K("p<d1t>"),o:B.K("p<bGD>"),h:B.K("p<q>"),b:B.K("r"),B:B.K("Oc"),l:B.K("aYm")}};
(a=>{a["ZzDQdfsO9e+kNiZCUrY0iots340="]=a.current})($__dart_deferred_initializers__);