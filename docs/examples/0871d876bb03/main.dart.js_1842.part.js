((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,B,E,A={
ddR(d,e,f,g,h,i,j,k,l){return new A.JB(i,d,h,e,k,f,l,j,g,null)},
Hl:function Hl(d,e,f){this.a=d
this.b=e
this.c=f},
ddQ:function ddQ(d,e){this.a=d
this.b=e},
P3:function P3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},
hzt:function hzt(d,e){this.a=d
this.b=e},
JA:function JA(d,e,f){this.a=d
this.b=e
this.d=f},
aKB:function aKB(d,e){this.a=d
this.b=e},
Me:function Me(d,e,f){this.a=d
this.b=e
this.c=f},
Mf:function Mf(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
JB:function JB(d,e,f,g,h,i,j,k,l,m){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.Q=l
_.a=m},
hzu:function hzu(d,e){this.a=d
this.b=e},
hzv:function hzv(){},
hzw:function hzw(d,e){this.a=d
this.b=e},
hzx:function hzx(d,e){this.a=d
this.b=e},
hzy:function hzy(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hzz:function hzz(d,e){this.a=d
this.b=e},
hzA:function hzA(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,F,G,H
J=c[1]
C=c[0]
B=c[2]
E=c[389]
A=a.updateHolder(c[166],A)
D=c[1423]
F=c[363]
G=c[392]
H=c[386]
A.Hl.prototype={
j(d,e){if(e==null)return!1
return e instanceof A.Hl&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga8(d){return C.aM(this.a,this.b,this.c,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
A.ddQ.prototype={
a9(){return"RawPageWindowShape."+this.b}}
A.P3.prototype={
am8(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.eef
x=B.p.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.b5l
s=t&&e<=2*v+2*w+3
r=C.eJ(e+2,s,!1,y.e)
q=new A.hzt(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.FP?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.l)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new A.Hl(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new A.Hl(u,u,!1):new A.Hl(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof A.P3)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.H(e.e,w.e)
return x},
ga8(d){var x=this
return C.aM(x.a,x.b,x.c,!0,x.e,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
A.JA.prototype={}
A.aKB.prototype={
a9(){return"RawPageStep."+this.b}}
A.Me.prototype={}
A.Mf.prototype={}
A.JB.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=F.W(d),j=m.e,i=new A.hzu(m,k),h=m.c,g=m.x.am8(h,m.d),f=y.u,e=C.a([],f)
for(x=J.T(g),w=y.q,v=m.Q,u=m.f,t=y.k;x.B();){s=x.gF()
r=s.c
q=s.a
p=""+q
if(r)e.push(new E.bZ(new C.a_(!0,u.$2(d,new A.JA(s,!1,C.ap(t))),l),new E.ay("gap "+p,w)))
else{r=q===h
q=i.$1(q)
o=r?new A.hzv():new A.hzw(j,s)
e.push(new F.dZ(new A.hzx(m,s),l,o,l,l,r,!1,l,l,!1,v,B.r,l,l,l,l,q,l,l,G.ag,r,l,!1,l,!0,!0,!0,new E.ay("page "+p,w)))}}h=new A.hzy(m,k,!0,j)
x=h.$1(D.Qa)
h=h.$1(D.aj0)
n=m.w.$2(d,new A.Mf(e,g,x,h))
if(n==null){f=C.a([],f)
if(x!=null)f.push(x)
B.d.D(f,e)
if(h!=null)f.push(h)
n=H.D(f,B.i,l,B.b,B.f,0,l,l)}h=m.y
if(h==null)return n
return C.J(l,l,l,n,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,h,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,B.fcT,l,l,l,l,l,l,l,l,l,l,B.n,l)}}
var z=a.updateTypes(["b?(aKB)"])
A.hzt.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:326}
A.hzu.prototype={
$1(d){return this.b.ii(d+1,this.a.d)},
$S:22}
A.hzv.prototype={
$0(){},
$S:0}
A.hzw.prototype={
$0(){return this.a.$1(this.b.a)},
$S:0}
A.hzx.prototype={
$3(d,e,f){var x=this.b,w=this.a
return w.f.$2(d,new A.JA(x,x.a===w.c,e))},
$S:13}
A.hzy.prototype={
$1(d){var x=this,w=null,v=x.a,u=d===D.Qa,t=v.c,s=u?t-1:t+1,r=s>=0&&s<v.d
t=x.b
u=u?t.gdH():t.gdl()
t=x.c&&r?new A.hzz(x.d,s):w
return F.bz(w,!1,new A.hzA(v.r,d,r,s),w,w,!0,w,!0,w,w,!1,new E.ay(d,y.g),!0,B.r,!1,v.Q,w,w,t,w,G.ag,!1,w,u,w,w,w,w)},
$S:z+0}
A.hzz.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.hzA.prototype={
$3(d,e,f){var x=this,w=x.c?x.d:null
return x.a.$2(d,new A.Me(x.b,w,e))},
$S:13};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a8,[A.Hl,A.P3,A.JA,A.Me,A.Mf])
x(C.fZ,[A.ddQ,A.aKB])
w(A.hzt,C.dX)
w(A.JB,C.i)
x(C.d7,[A.hzu,A.hzx,A.hzy,A.hzA])
x(C.dY,[A.hzv,A.hzw,A.hzz])})()
C.cw(b.typeUniverse,JSON.parse('{"JB":{"i":[],"b":[]}}'))
var y={l:C.M("o<Hl>"),u:C.M("o<b>"),g:C.M("ay<aKB>"),q:C.M("ay<m>"),k:C.M("a0"),e:C.M("z")};(function constants(){var x=a.makeConstList
D.FP=new A.ddQ(2,"stable")
D.a2X=new A.P3(1,1,D.FP,null)
D.eef=x([],y.l)
D.Qa=new A.aKB(0,"previous")
D.aj0=new A.aKB(1,"next")
D.b5l=new A.ddQ(0,"compact")})()};
(a=>{a["lV65aYPND/lySNmIdFyvSABeNcg="]=a.current})($__dart_deferred_initializers__);