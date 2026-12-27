((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
hD(d,e,f,g,h,i){return new A.bMZ(g,d,i,h,f,e,null)},
uJF(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.J;;x=t){v={}
if(x instanceof E.FS){u=x.gXa()
if(u==null){v=d.fy
if(v==null)v=B.P(B.ct(r+B.bi(d).V(0)+"#"+B.de(d)))
v=new B.x(0,0,0+v.a,0+v.b)}else v=u.bR(w)
return v}v.a=null
v.b=0
x.ec(new A.nGU(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.P(B.ct(r+B.bi(d).V(0)+"#"+B.de(d)))
return new B.x(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e6){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
tMd(d,e,f){var x
switch(d.a){case 0:x=C.qQ
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.qQ
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.qQ
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.qQ
break
default:x=null}return x},
bMZ:function bMZ(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.x=g
_.y=h
_.c=i
_.a=j},
a6J:function a6J(d,e,f){this.dV$=d
this.ai$=e
this.a=f},
c3G:function c3G(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.N=d
_.a_=e
_.U=f
_.ag=g
_.aq=h
_.aD=i
_.aE=j
_.aX=k
_.cG$=l
_.a4$=m
_.br$=n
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
nGV:function nGV(){},
nGU:function nGU(d){this.a=d},
nGW:function nGW(){},
nGY:function nGY(){},
nGX:function nGX(){},
nH_:function nH_(){},
nGZ:function nGZ(){},
mhO:function mhO(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
fbG:function fbG(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
ddC:function ddC(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
fZC:function fZC(){},
fZD:function fZD(){}},D
B=c[0]
C=c[2]
E=c[436]
A=a.updateHolder(c[394],A)
D=c[471]
A.bMZ.prototype={
aH(d){var x=this,w=null,v=B.dZ(d),u=new B.as(w,y.F)
u.am(w,y.d)
u=new A.c3G(x.e,x.f,x.r,D.B,x.x,x.y,v,C.c,0,w,w,new B.b0(),u)
u.aG()
u.D(0,w)
return u},
aV(d,e){var x,w=this
y.l.a(e)
e.sfU(w.e)
e.sjI(w.f)
e.sq3(w.r)
e.sb2i(D.B)
e.sWV(w.x)
e.saXr(w.y)
x=B.dZ(d)
e.sct(x)
e.sb38(C.c)}}
A.a6J.prototype={}
A.c3G.prototype={
sfU(d){if(this.N===d)return
this.N=d
this.ae()},
sjI(d){if(this.a_===d)return
this.a_=d
this.ae()},
sq3(d){if(this.U===d)return
this.U=d
this.ae()},
sb2i(d){if(this.ag===d)return
this.ag=d
this.ae()},
sWV(d){if(this.aq===d)return
this.aq=d
this.ae()},
saXr(d){if(this.aD===d)return
this.aD=d
this.ae()},
sct(d){if(this.aE==d)return
this.aE=d
this.ae()},
sb38(d){if(this.aX===d)return
this.aX=d
this.ae()},
gaHi(){switch(this.N.a){case 0:var x=this.aE===C.G
break
case 1:x=this.aX===C.jQ
break
default:x=null}return x},
gaHh(){switch(this.N.a){case 0:var x=this.aX===C.jQ
break
case 1:x=this.aE===C.G
break
default:x=null}return x},
eF(d){if(!(d.b instanceof A.a6J))d.b=new A.a6J(null,null,C.J)},
d6e(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.N.a){case 0:x=new B.ba([o,m,n,l])
break
case 1:x=new B.ba([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.nGV()
s=x.$1(p.gaHi()?v:w)
r=x.$1(p.gaHi()?w:v)
q=x.$1(p.gaHh()?t:u)
return new B.ba([s,r,q,x.$1(p.gaHh()?u:t)])},
cxF(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.FS){w=x.v$
if(w==null)break
v=w.gc_()
u=C.aE.e3(w.dy,e,v)
t=y.b.a(f.bd(0,u))
s=x.a3.a5(x.af).ns(t)
v=s.a
r=s.b
return new B.x(v,r,v+u.a,r+u.b)}if(!(x instanceof B.bU)||x.v$==null)break
v=x.v$
v.toString}return new B.x(0,0,0+f.a,0+f.b)},
bo0(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.N===C.y,i=j?new B.C(0,a2.b,0,1/0):new B.C(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.ddC(B.a([],f)),d=k.a4$,a0=B.aw(k).n("aC.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.d6e(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.U
q=C.d.gb5(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.ddC(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.U
q=C.d.gb5(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.fbG(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ai$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.z)(g),++p)g[p].dNd(k.aD)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.aq-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.mhO(g,o,a2.aL(j?new B.F(n,m):new B.F(m,n)),m)},
c6(d){return this.bo0(d,this.gcxE(),new A.nGW()).c},
b9(d){var x
switch(this.N.a){case 0:x=this.bc8(new A.nGY())
break
case 1:x=this.c6(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
b4(d){var x
switch(this.N.a){case 0:x=this.c6(D.cl).a
break
case 1:x=this.c6(new B.C(0,1/0,0,d)).a
break
default:x=null}return x},
b1(d){var x
switch(this.N.a){case 0:x=this.c6(new B.C(0,d,0,1/0)).b
break
case 1:x=this.bc8(new A.nGX())
break
default:x=null}return x},
b2(d){var x
switch(this.N.a){case 0:x=this.c6(new B.C(0,d,0,1/0)).b
break
case 1:x=this.c6(D.cl).b
break
default:x=null}return x},
bc8(d){var x,w=this.a4$,v=B.aw(this).n("aC.1"),u=0
while(w!=null){u=Math.max(u,B.fe(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ai$}return u},
hd(d){return this.vs(d)},
bs(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.bo0(y.a.a(B.T.prototype.ga6.call(a5)),new A.nGZ(),new A.nH_())
a5.fy=a6.c
x=a5.N===C.y
w=x?a5.gH().a:a5.gH().b
v=x?a5.gH().b:a5.gH().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.tMd(a5.ag,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.a_
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.tMd(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gaHi()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gaHh()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cF(d,e){return this.hX(d,e)},
I(d,e){return this.hw(d,e)}}
A.mhO.prototype={}
A.fbG.prototype={}
A.ddC.prototype={
dNd(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.fZC.prototype={
aK(d){var x,w,v
this.dM(d)
x=this.a4$
for(w=y.B;x!=null;){x.aK(d)
v=x.b
v.toString
x=w.a(v).ai$}},
aA(){var x,w,v
this.dJ()
x=this.a4$
for(w=y.B;x!=null;){x.aA()
v=x.b
v.toString
x=w.a(v).ai$}}}
A.fZD.prototype={}
var z=a.updateTypes(["o(o)","x(G,C,F)"])
A.nGV.prototype={
$1(d){return Math.max(0,d)},
$S:7}
A.nGU.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:38}
A.nGW.prototype={
$2(d,e){return d.a0(C.aE,e,d.gc_())},
$S:43}
A.nGY.prototype={
$1(d){return d.a0(C.aU,1/0,d.gb7())},
$S:28}
A.nGX.prototype={
$1(d){return d.a0(C.bo,1/0,d.gbo())},
$S:28}
A.nH_.prototype={
$2(d,e){d.bq(e,!0)
return d.gH()},
$S:43}
A.nGZ.prototype={
$3(d,e,f){return A.uJF(d)},
$S:1991};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.c3G.prototype,"gcxE",0,3,null,["$3"],["cxF"],1,0,0)
w(v,"gb7","b9",0)
w(v,"gaJ","b4",0)
w(v,"gbo","b1",0)
w(v,"gbf","b2",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bMZ,B.dv)
v(A.a6J,B.e4)
v(A.fZC,B.G)
v(A.fZD,A.fZC)
v(A.c3G,A.fZD)
u(B.db,[A.nGV,A.nGU,A.nGY,A.nGX,A.nGZ])
u(B.dV,[A.nGW,A.nH_])
u(B.ac,[A.mhO,A.fbG,A.ddC])
x(A.fZC,B.aC)
w(A.fZD,B.bk)})()
B.ci(b.typeUniverse,JSON.parse('{"bMZ":{"dv":[],"aS":[],"b":[]},"a6J":{"e4":["G"],"e6":[],"fy":["G"],"f9":[]},"c3G":{"bk":["G","a6J"],"G":[],"aC":["G","a6J"],"T":[],"aV":[],"aC.1":"a6J","bk.1":"a6J","bk.0":"G","aC.0":"G"}}'))
var y={a:B.N("C"),d:B.N("cE"),v:B.N("n<fbG>"),o:B.N("n<ddC>"),h:B.N("n<o>"),F:B.N("as<cE>"),b:B.N("p"),B:B.N("a6J"),l:B.N("c3G")}};
(a=>{a["0ZCeGr8ec2xweFxFYRNoUlzRtxI="]=a.current})($__dart_deferred_initializers__);