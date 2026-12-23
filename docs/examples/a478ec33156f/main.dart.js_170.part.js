((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
poy(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.d_([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qfa(d,e,f){var x
A:{if(D.ci===d||D.pv===d){x=e-f
break A}if(D.vj===d){x=e-0.5857864376269049*f
break A}if(D.aif===d||D.aig===d){x=e
break A}if(D.aih===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
oEe(d,e){var x,w=B.mK(d,e,0.3333333333333333)
w.toString
x=B.mK(d,e,0.6666666666666666)
x.toString
return new B.d_([d,w,x,e])},
pkH(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.d_([v,new B.p(s+t*m,u+w*m),new B.p(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
oDf(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.pkH(new A.nl3(),new A.nl4(),2)
case 5:return A.pkH(new A.nl5(),new A.nl6(),2)
case 1:return D.ea6
case 2:return B.a([A.oEe(C.k0,C.df)],y.e)
case 3:return B.a([A.oEe(C.k0,G.z_),A.oEe(G.z_,C.df)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cF(x)))
v=new A.nl7()
u=B.a([C.k0],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.p(v.$2(1-(t-1)/x,e),r))
u.push(new B.p(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mK(s,p,0.3333333333333333)
o.toString
n=B.mK(s,p,0.6666666666666666)
n.toString
x.push(new B.d_([s,o,n,p]))}return x}},
qm_(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.p((i+t)/2,(h+s)/2)
C.d.kJ(f,w)
C.d.a6m(f,w,B.a([new B.d_([p,new B.p(r,l),new B.p(i,h),g]),new B.d_([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
poU(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eJ(8,D.f2B,!1,y.S)
for(x=y.e,w=J.cE(d),v=0;v<6;++v){u=D.Yg[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.qm_(A.oDf(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.d_([new B.p(o.a+m.a*t,o.b+m.b*t),new B.p(l.a+k.a*t,l.b+k.b*t),new B.p(j.a+i.a*t,j.b+i.b*t),new B.p(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
npU(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.Yg[x]===d?1:0)
return w},
oEd(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cE(d),w=J.cE(e),v=0;v<x.gah(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
agi(d){var x,w,v
for(x=J.cE(d),w=0,v=1;v<x.gah(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.Yg[w]},
eRZ(d){var x,w,v,u=A.agi(d).a
for(x=J.cE(d),w=0;w<x.gah(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
u2(d,e,f,g,h){var x=null
return new A.na(h,x,d,f,e?D.b6e:D.FE,x,x,x,0,g)},
Y3(d){var x,w,v,u=null
A:{if(d instanceof A.na){x=d
break A}if(d instanceof B.ct){w=d.a
v=d.b
x=A.u2(v,!1,u,w,D.ci)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.u2(v,!1,u,w,D.pv)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.u2(v,!1,u,w,D.vj)
break A}if(d instanceof B.lP){w=d.a
x=A.u2(C.bw,!0,u,w,D.ci)
break A}x=u
break A}return x},
p4v(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.oEd(d.gai1(),e.gai1(),f)
if(d.gaze()||e.gaze()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.oEd(d.aG0(v),e.aG0(v),f))
u=C.d.cM(w,new A.hwl())
t=B.fJ(d.a,e.a,f)
s=A.agi(x)
r=A.agi(w[0])
q=A.agi(w[1])
p=A.agi(w[2])
o=A.agi(w[3])
n=B.rn(d.d,e.d,f)
n.toString
m=A.poy(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bt(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eRZ(x)
if(u)w=null
j=B.pW(d.x,e.x,f)
i=B.bt(d.y,e.y,f)
i.toString
return new A.na(s,new A.dbU(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fJ(d.a,e.a,f)
t=A.agi(x)
s=B.rn(d.d,e.d,f)
s.toString
r=A.poy(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bt(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eRZ(x)
o=B.pW(d.x,e.x,f)
n=B.bt(d.y,e.y,f)
n.toString
return new A.na(t,null,s,q,r,p,null,o,n,w)},
pUJ(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.by(d[x],e[x]))return!1
return!0},
OJ:function OJ(d,e){this.a=d
this.b=e},
nl3:function nl3(){},
nl4:function nl4(){},
nl5:function nl5(){},
nl6:function nl6(){},
nl7:function nl7(){},
dbU:function dbU(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hwu:function hwu(){},
na:function na(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
hwq:function hwq(){},
hwl:function hwl(){},
hwp:function hwp(){},
hwm:function hwm(d,e){this.a=d
this.b=e},
hwo:function hwo(d,e,f){this.a=d
this.b=e
this.c=f},
hwn:function hwn(d,e){this.a=d
this.b=e},
hwk:function hwk(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hwr:function hwr(){},
mf:function mf(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hws:function hws(d){this.a=d},
hwt:function hwt(){},
ebl:function ebl(){},
ebm:function ebm(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[307],A)
D=c[861]
E=c[581]
G=c[808]
H=c[340]
F=c[403]
A.OJ.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.dbU.prototype={
gaC0(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cM(this.gaC0(),new A.hwu())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.dbU&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aM(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
ml(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.an(s,", ")+")"},
N(d){return this.ml()}}
A.na.prototype={
gBJ(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gai1(){var x=this.r
return x==null?A.npU(this.b):x},
gaze(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aG0(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaC0()[d]
if(w!=null)return A.npU(w)
return this.gai1()},
gafv(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.ci){w=x.c
w=w==null?null:C.d.cM(w.gaC0(),new A.hwq())
w=w!==!1}return w},
aL2(d,e){var x=this,w=x.x
return new A.na(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.I:w).G(0,d),Math.max(x.y,e),x.a)},
rg(d){return this.aL2(d,0)},
geZ(){var x=this.a.gi3()
return new B.L(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bl(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bl(0,d)
return new A.na(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
ajz(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.FE
return new A.na(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bg(d){var x=null
return this.ajz(x,x,x,d,x)},
jG(d){var x=null
return this.ajz(d,x,x,x,x)},
aI4(d,e){return this.ajz(d,e,null,null,null)},
kc(d,e){var x=A.Y3(d)
if(x!=null)return A.p4v(x,this,e)
return this.uw(d,e)},
km(d,e){var x=A.Y3(d)
if(x!=null)return A.p4v(this,x,e)
return this.ux(d,e)},
bfO(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a4(a4),a1=d.x,a2=a1==null?null:a1.a4(a4)
if(a2==null)a2=C.I
x=a3.aB(-a5)
w=new A.hwp()
v=new A.hwn(new A.hwm(d,w),new A.hwo(d,Math.max(x.gaF()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.C
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaze()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aG0(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eJ(4,d.gai1(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].u3(0,C.av)
o=g[1].u3(0,C.av)
f=g[2].u3(0,C.av)
e=B.qY(x,g[3].u3(0,C.av),f,a1,o).Gb()
return new B.bF(x,B.a([new B.aq(e.e,e.f),new B.aq(e.r,e.w),new B.aq(e.x,e.y),new B.aq(e.z,e.Q)],y.K),m)},
a29(d,e,f){var x=this.bfO(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qY(x.a,w[3],t,v,u)},
cA5(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.p(e,d),new B.p(a0,d),new B.p(a0,a1),new B.p(e,a1)],y.g)
a1=$.C()
e=B.a([],y.v)
x=new B.ac(a1.r,C.O,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.hwk(a2,v,s,r)
p=q.$1(C.k0)
u=p.a
t=p.b
if(v===0){u=new B.bo(u,t)
e.push(u)
t=x.f
if(t!=null)u.bM(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.ao(u,t)
e.push(u)
t=x.f
if(t!=null)u.bM(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.oDf(a1,s,r):A.poU(w,s,r)
else{n=a5[v]
o=A.eRZ(n)==null?A.oDf(A.agi(n),s,r):A.poU(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.A)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.oA(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bM(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.I(new B.de())
return x},
CH(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gafv()){x=new B.ac($.C().r,C.O,null,null,B.a([],y.v))
x.I(new B.eE(p.a29(d,e,f)))
return x}x=$.pC0()
B.mH(p)
w=x.a.get(p)
if(w==null){w=B.av(y.z,y.i)
x.a3(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bF(new B.D(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gah(w)>=8)w.bX(0)
q=p.bfO(new B.y(0,0,0+v,0+t),e,f)
r=p.cA5(q.a,q.b,q.c)
w.a3(0,s,r)}return r.bL(new B.p(x,u))},
cK(d,e){return this.CH(d,e,0)},
ih(d){return this.cK(d,null)},
hg(d,e){return this.CH(d,e,this.a.gi3())},
mn(d){return this.hg(d,null)},
gqk(){return!0},
mO(d,e,f,g){if(this.gafv())d.c1(this.a29(e,g,0),f)
else d.aa(this.CH(e,g,0),f)},
we(d,e,f){return this.mO(d,e,f,null)},
fK(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b7)return
x=t.b
if(x===0){if(u.gafv())d.c1(u.a29(e,f,0),t.lB())
else d.aa(u.CH(e,f,0),t.lB())
return}if(u.gafv()){x=u.a29(e,f,-t.gww())
w=u.a29(e,f,t.gi3())
$.C()
v=B.G()
v.r=t.a.gt()
d.y5(x,w,v)
return}d.aa(u.CH(e,f,-(x*t.d)/2),t.lB())},
J(d,e){return this.fK(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.na&&e.a.j(0,x.a)&&e.b===x.b&&J.H(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.by(e.r,x.r)&&A.pUJ(e.w,x.w)&&J.H(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.da(v)
x=w.w
if(x==null)x=null
else x=B.da(new B.rs(x,new A.hwr(),B.aP(x).m("rs<1,a8?>")))
return B.aM(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gBJ())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.an(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.ml()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.mf.prototype={
he(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
boJ(d,e){var x,w,v,u=this,t=null,s=d===E.bl
if(s||d===E.bd)x=C.bw
else{x=u.he(d)
x=B.fB(new B.aq(x,x))}w=s?D.b6e:D.FE
v=s?u.r:t
return new A.na(u.a,t,x,v,w,u.w,t,t,0,e)},
EW(d){return this.boJ(d,C.p)},
aGW(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bd
x=d.b
if(x==null)x=E.bd
w=d.c
if(w==null)w=E.bd
v=d.d
if(v==null)v=E.bd
if(i===x&&x===w&&w===v)return k.boJ(i,e)
u=new A.hws(k)
t=new A.hwt()
s=C.d.k(B.a([i,x,w,v],y.U),E.bl)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.na(k.a,j,new H.iJ(r,q,p,u),l,new B.d_([o,n,m,t]),k.w,j,j,0,e)},
q4(d){return this.aGW(d,C.p)},
tO(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mf(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Le(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mf(v,u,t,s,r,q,x.r,w)},
bpU(d){var x=null
return this.Le(x,d,x,x,x,x)},
bq4(d){var x=null
return this.Le(x,x,x,x,d,x)},
bq_(d){var x=null
return this.Le(x,x,x,d,x,x)},
bpY(d){var x=null
return this.Le(x,x,d,x,x,x)},
bpT(d){var x=null
return this.Le(d,x,x,x,x,x)},
bq6(d){var x=null
return this.Le(x,x,x,x,x,d)},
ajA(d,e,f,g,h){return this.Le(d,e,f,g,h,null)},
a4V(d,e,f,g){return this.Le(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mf&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.by(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.da(w)
return B.aM(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.ebl.prototype={}
A.ebm.prototype={}
var z=a.updateTypes(["z(OJ?)","aq(mL)","q(mL)"])
A.nl3.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:235}
A.nl4.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:235}
A.nl5.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:235}
A.nl6.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:235}
A.nl7.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cp(e*d)/e},
$S:14}
A.hwu.prototype={
$1(d){return d==null},
$S:z+0}
A.hwq.prototype={
$1(d){return d==null||d===D.ci},
$S:z+0}
A.hwl.prototype={
$1(d){return A.eRZ(d)==null},
$S:1794}
A.hwp.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cE(d),w=0,v=0;v<6;++v){u=D.Yg[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qfa(u,e,f)}return w},
$S:790}
A.hwm.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:790}
A.hwo.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eT(this.c.$3(d,x,e)),0))},
$S:1796}
A.hwn.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aq(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a4h(w,new B.aq(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1797}
A.hwk.prototype={
$1(d){var x=this,w=x.b
return x.a[w].au(0,D.eiO[w].bl(0,d.a*x.c)).au(0,D.e3o[w].bl(0,d.b*x.d))},
$S:340}
A.hwr.prototype={
$1(d){return d},
$S:476}
A.hws.prototype={
$1(d){var x
if(d===E.bd||d===E.bl)x=C.av
else{x=this.a.he(d)
x=new B.aq(x,x)}return x},
$S:z+1}
A.hwt.prototype={
$1(d){return d===E.bl?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.OJ,B.fV)
v(B.d6,[A.nl3,A.nl4,A.nl5,A.nl6,A.hwu,A.hwq,A.hwl,A.hwp,A.hwm,A.hwn,A.hwk,A.hwr,A.hws,A.hwt])
v(B.dX,[A.nl7,A.hwo])
v(B.a8,[A.ebm,A.ebl])
w(A.dbU,A.ebm)
w(A.na,B.df)
w(A.mf,A.ebl)
x(A.ebl,B.bB)
x(A.ebm,B.bB)})()
B.cw(b.typeUniverse,JSON.parse('{"na":{"df":[],"f3":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("qP"),b:x("o<U<q>>"),g:x("o<p>"),v:x("o<eH>"),K:x("o<aq>"),U:x("o<mL>"),e:x("o<+(p,p,p,p)>"),s:x("o<m>"),n:x("o<q>"),m:x("o<OJ?>"),H:x("U<q>"),i:x("iN"),z:x("+(D,nq?,q)"),S:x("+(p,p,p,p)"),Q:x("r_")}})();(function constants(){var x=a.makeConstList
D.vj=new A.OJ(2,"bevel")
D.ci=new A.OJ(0,"round")
D.FE=new B.d_([0,0,0,0])
D.e3o=x([C.k0,C.df,F.JN,F.ok],y.g)
D.pv=new A.OJ(1,"continuous")
D.aif=new A.OJ(3,"notch")
D.aig=new A.OJ(4,"step")
D.aih=new A.OJ(5,"concave")
D.Yg=x([D.ci,D.pv,D.vj,D.aif,D.aig,D.aih],B.M("o<OJ>"))
D.eCX=new B.p(0.72,0)
D.eDu=new B.p(0.44,0)
D.aZQ=new B.p(0.22,0.22)
D.f2p=new B.d_([C.k0,D.eCX,D.eDu,D.aZQ])
D.eBR=new B.p(0,0.44)
D.eCf=new B.p(0,0.72)
D.f2r=new B.d_([D.aZQ,D.eBR,D.eCf,C.df])
D.ea6=x([D.f2p,D.f2r],y.e)
D.eiO=x([C.df,F.JN,F.ok,C.k0],y.g)
D.vi=new A.mf(D.ci,4,8,12,16,28,null,null)
D.b6e=new B.d_([1,1,1,1])
D.f2B=new B.d_([C.G,C.G,C.G,C.G])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"qK2","pC0",()=>B.qu("RawCornerBorder paths"))})()};
(a=>{a["s2uplsE4uFzNuBxE1VCJ7Amy97g="]=a.current})($__dart_deferred_initializers__);