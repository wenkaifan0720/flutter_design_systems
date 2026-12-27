((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
tXd(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.ba([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
uY1(d,e,f){var x
A:{if(D.cX===d||D.qL===d){x=e-f
break A}if(D.vK===d){x=e-0.5857864376269049*f
break A}if(D.ab5===d||D.ab6===d){x=e
break A}if(D.atC===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
t0z(d,e){var x,w=B.o2(d,e,0.3333333333333333)
w.toString
x=B.o2(d,e,0.6666666666666666)
x.toString
return new B.ba([d,w,x,e])},
tSG(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.ba([v,new B.p(s+t*m,u+w*m),new B.p(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
tUp(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.tSG(new A.qoH(),new A.qoI(),2)
case 5:return A.tSG(new A.qoJ(),new A.qoK(),2)
case 1:return D.ePq
case 2:return B.a([A.t0z(C.k8,C.dT)],y.e)
case 3:return B.a([A.t0z(C.k8,G.Dm),A.t0z(G.Dm,C.dT)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cC(x)))
v=new A.qoL()
u=B.a([C.k8],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.p(v.$2(1-(t-1)/x,e),r))
u.push(new B.p(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.o2(s,p,0.3333333333333333)
o.toString
n=B.o2(s,p,0.6666666666666666)
n.toString
x.push(new B.ba([s,o,n,p]))}return x}},
v4t(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aD(d,y.S)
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
C.d.l5(f,w)
C.d.a2o(f,w,B.a([new B.ba([p,new B.p(r,l),new B.p(i,h),g]),new B.ba([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
v1Q(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eV(8,D.fWl,!1,y.S)
for(x=y.e,w=J.cy(d),v=0;v<6;++v){u=D.a5j[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.v4t(A.tUp(u,e,f))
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
r.push(new B.ba([new B.p(o.a+m.a*t,o.b+m.b*t),new B.p(l.a+k.a*t,l.b+k.b*t),new B.p(j.a+i.a*t,j.b+i.b*t),new B.p(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
qua(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.a5j[x]===d?1:0)
return w},
t0y(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cy(d),w=J.cy(e),v=0;v<x.gab(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
asu(d){var x,w,v
for(x=J.cy(d),w=0,v=1;v<x.gab(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.a5j[w]},
h30(d){var x,w,v,u=A.asu(d).a
for(x=J.cy(d),w=0;w<x.gab(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
xy(d,e,f,g,h){var x=null
return new A.ox(h,x,d,f,e?D.bo_:D.KR,x,x,x,0,g)},
a57(d){var x,w,v,u=null
A:{if(d instanceof A.ox){x=d
break A}if(d instanceof B.cQ){w=d.a
v=d.b
x=A.xy(v,!1,u,w,D.cX)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.xy(v,!1,u,w,D.qL)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.xy(v,!1,u,w,D.vK)
break A}if(d instanceof B.nC){w=d.a
x=A.xy(C.bK,!0,u,w,D.cX)
break A}x=u
break A}return x},
tzF(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.t0y(d.gath(),e.gath(),f)
if(d.gaMa()||e.gaMa()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.t0y(d.aUq(v),e.aUq(v),f))
u=C.d.cD(w,new A.j6Z())
t=B.hL(d.a,e.a,f)
s=A.asu(x)
r=A.asu(w[0])
q=A.asu(w[1])
p=A.asu(w[2])
o=A.asu(w[3])
n=B.ve(d.d,e.d,f)
n.toString
m=A.tXd(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bH(l,e.e,f)
else l=f<0.5?l:e.e
k=A.h30(x)
if(u)w=null
j=B.t9(d.x,e.x,f)
i=B.bH(d.y,e.y,f)
i.toString
return new A.ox(s,new A.e5s(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.hL(d.a,e.a,f)
t=A.asu(x)
s=B.ve(d.d,e.d,f)
s.toString
r=A.tXd(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bH(q,e.e,f)
else q=f<0.5?q:e.e
p=A.h30(x)
o=B.t9(d.x,e.x,f)
n=B.bH(d.y,e.y,f)
n.toString
return new A.ox(t,null,s,q,r,p,null,o,n,w)},
uxQ(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bp(d[x],e[x]))return!1
return!0},
RO:function RO(d,e){this.a=d
this.b=e},
qoH:function qoH(){},
qoI:function qoI(){},
qoJ:function qoJ(){},
qoK:function qoK(){},
qoL:function qoL(){},
e5s:function e5s(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
j77:function j77(){},
ox:function ox(d,e,f,g,h,i,j,k,l,m){var _=this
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
j73:function j73(){},
j6Z:function j6Z(){},
j72:function j72(){},
j7_:function j7_(d,e){this.a=d
this.b=e},
j71:function j71(d,e,f){this.a=d
this.b=e
this.c=f},
j70:function j70(d,e){this.a=d
this.b=e},
j6Y:function j6Y(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
j74:function j74(){},
oh:function oh(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
j75:function j75(d){this.a=d},
j76:function j76(){},
ffz:function ffz(){},
ffA:function ffA(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[331],A)
D=c[1001]
E=c[721]
G=c[935]
H=c[375]
F=c[471]
A.RO.prototype={
aa(){return"RawCornerStyle."+this.b}}
A.e5s.prototype={
gaPj(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb3(d){return C.d.cD(this.gaPj(),new A.j77())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.e5s&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga9(d){var x=this
return B.aT(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
nS(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.ar(s,", ")+")"},
V(d){return this.nS()}}
A.ox.prototype={
gBi(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gath(){var x=this.r
return x==null?A.qua(this.b):x},
gaMa(){if(this.w==null){var x=this.c
x=x==null?null:x.gb3(0)
x=x===!1}else x=!0
return x},
aUq(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaPj()[d]
if(w!=null)return A.qua(w)
return this.gath()},
gapS(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cX){w=x.c
w=w==null?null:C.d.cD(w.gaPj(),new A.j73())
w=w!==!1}return w},
aZR(d,e){var x=this,w=x.x
return new A.ox(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.C:w).G(0,d),Math.max(x.y,e),x.a)},
ur(d){return this.aZR(d,0)},
gfL(){var x=this.a.giS()
return new B.K(x,x,x,x)},
O(d){var x,w=this,v=w.a.O(d),u=w.d.bn(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bn(0,d)
return new A.ox(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
av0(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.KR
return new A.ox(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bG(d){var x=null
return this.av0(x,x,x,d,x)},
kH(d){var x=null
return this.av0(d,x,x,x,x)},
aWB(d,e){return this.av0(d,e,null,null,null)},
lp(d,e){var x=A.a57(d)
if(x!=null)return A.tzF(x,this,e)
return this.x3(d,e)},
lB(d,e){var x=A.a57(d)
if(x!=null)return A.tzF(this,x,e)
return this.x4(d,e)},
bAL(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a5(a4),a1=d.x,a2=a1==null?null:a1.a5(a4)
if(a2==null)a2=C.C
x=a3.ap(-a5)
w=new A.j72()
v=new A.j70(new A.j7_(d,w),new A.j71(d,Math.max(x.gaF()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.G
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaMa()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aUq(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eV(4,d.gath(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].wy(0,C.aB)
o=g[1].wy(0,C.aB)
f=g[2].wy(0,C.aB)
e=B.rg(x,g[3].wy(0,C.aB),f,a1,o).G5()
return new B.be(x,B.a([new B.ar(e.e,e.f),new B.ar(e.r,e.w),new B.ar(e.x,e.y),new B.ar(e.z,e.Q)],y.K),m)},
a9O(d,e,f){var x=this.bAL(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.rg(x.a,w[3],t,v,u)},
daB(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.p(a0,a1),new B.p(a2,a1),new B.p(a2,a3),new B.p(a0,a3)],y.g)
a3=$.A()
a0=B.a([],y.v)
x=new B.ae(a3.r,C.N,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.j6Y(a4,u,s,r)
p=q.$1(C.k8)
a3=p.a
t=p.b
if(u===0){a3=new B.bj(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bI(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.aq(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bI(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.h30(o)==null?A.asu(o):d
if(n==null){o.toString
m=A.v1Q(o,s,r)}else m=A.tUp(n,s,r)
l=n===D.vK||n===D.ab5||n===D.ab6
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.z)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.aq(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bI(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.n8(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bI(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.K(new B.dm())
return x},
EL(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gapS()){x=new B.ae($.A().r,C.N,null,null,B.a([],y.v))
x.K(new B.f0(p.a9O(d,e,f)))
return x}x=$.udg()
B.m0(p)
w=x.a.get(p)
if(w==null){w=B.ax(y.z,y.i)
x.a1(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.be(new B.F(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gab(w)>=8)w.bO(0)
q=p.bAL(new B.x(0,0,0+v,0+t),e,f)
r=p.daB(q.a,q.b,q.c)
w.a1(0,s,r)}return r.bR(new B.p(x,u))},
dd(d,e){return this.EL(d,e,0)},
jj(d){return this.dd(d,null)},
iu(d,e){return this.EL(d,e,this.a.giS())},
nV(d){return this.iu(d,null)},
gtB(){return!0},
o8(d,e,f,g){if(this.gapS())d.bS(this.a9O(e,g,0),f)
else d.a8(this.EL(e,g,0),f)},
z4(d,e,f){return this.o8(d,e,f,null)},
hE(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.bh)return
x=t.b
if(x===0){if(u.gapS())d.bS(u.a9O(e,f,0),t.ms())
else d.a8(u.EL(e,f,0),t.ms())
return}if(u.gapS()){x=u.a9O(e,f,-t.gzv())
w=u.a9O(e,f,t.giS())
$.A()
v=B.E()
v.r=t.a.gq()
d.xl(x,w,v)
return}d.a8(u.EL(e,f,-(x*t.d)/2),t.ms())},
I(d,e){return this.hE(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.ox&&e.a.j(0,x.a)&&e.b===x.b&&J.J(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bp(e.r,x.r)&&A.uxQ(e.w,x.w)&&J.J(e.x,x.x)&&e.y===x.y},
ga9(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dj(v)
x=w.w
if(x==null)x=null
else x=B.dj(new B.qN(x,new A.j74(),B.aL(x).n("qN<1,ac?>")))
return B.aT(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
V(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gBi())x="full"
else{w=u.d
x=t.length===0?w.V(0):w.V(0)+", full at "+C.d.ar(t,", ")}t=u.c
v=t==null||t.gb3(0)?"":" "+t.nS()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.V(0)+")"}}
A.oh.prototype={
hn(d){var x,w=this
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
bM1(d,e){var x,w,v,u=this,t=null,s=d===E.bA
if(s||d===E.bJ)x=C.bK
else{x=u.hn(d)
x=B.hq(new B.ar(x,x))}w=s?D.bo_:D.KR
v=s?u.r:t
return new A.ox(u.a,t,x,v,w,u.w,t,t,0,e)},
H4(d){return this.bM1(d,C.w)},
aVg(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bJ
x=d.b
if(x==null)x=E.bJ
w=d.c
if(w==null)w=E.bJ
v=d.d
if(v==null)v=E.bJ
if(i===x&&x===w&&w===v)return k.bM1(i,e)
u=new A.j75(k)
t=new A.j76()
s=C.d.k(B.a([i,x,w,v],y.U),E.bA)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.ox(k.a,j,new H.k1(r,q,p,u),l,new B.ba([o,n,m,t]),k.w,j,j,0,e)},
tm(d){return this.aVg(d,C.w)},
wh(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.oh(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Q4(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.oh(v,u,t,s,r,q,x.r,w)},
bNf(d){var x=null
return this.Q4(x,d,x,x,x,x)},
aWu(d){var x=null
return this.Q4(x,x,x,x,d,x)},
bNo(d){var x=null
return this.Q4(x,x,x,d,x,x)},
bNl(d){var x=null
return this.Q4(x,x,d,x,x,x)},
bNe(d){var x=null
return this.Q4(d,x,x,x,x,x)},
bNu(d){var x=null
return this.Q4(x,x,x,x,x,d)},
av2(d,e,f,g,h){return this.Q4(d,e,f,g,h,null)},
ad2(d,e,f,g){return this.Q4(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.oh&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bp(e.w,w.w)
else x=!0
return x},
ga9(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dj(w)
return B.aT(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.ffz.prototype={}
A.ffA.prototype={}
var z=a.updateTypes(["w(RO?)","ar(ow)","o(ow)"])
A.qoH.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:165}
A.qoI.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:165}
A.qoJ.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:165}
A.qoK.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:165}
A.qoL.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cZ(e*d)/e},
$S:14}
A.j77.prototype={
$1(d){return d==null},
$S:z+0}
A.j73.prototype={
$1(d){return d==null||d===D.cX},
$S:z+0}
A.j6Z.prototype={
$1(d){return A.h30(d)==null},
$S:2006}
A.j72.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cy(d),w=0,v=0;v<6;++v){u=D.a5j[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.uY1(u,e,f)}return w},
$S:686}
A.j7_.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:686}
A.j71.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.fe(this.c.$3(d,x,e)),0))},
$S:2008}
A.j70.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ar(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.E(g,0,1)
if(g===0)return w
x=this.b
x=B.adR(w,new B.ar(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:2009}
A.j6Y.prototype={
$1(d){var x=this,w=x.b
return x.a[w].az(0,D.eZK[w].bn(0,d.a*x.c)).az(0,D.eHo[w].bn(0,d.b*x.d))},
$S:354}
A.j74.prototype={
$1(d){return d},
$S:597}
A.j75.prototype={
$1(d){var x
if(d===E.bJ||d===E.bA)x=C.aB
else{x=this.a.hn(d)
x=new B.ar(x,x)}return x},
$S:z+1}
A.j76.prototype={
$1(d){return d===E.bA?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.RO,B.hb)
v(B.db,[A.qoH,A.qoI,A.qoJ,A.qoK,A.j77,A.j73,A.j6Z,A.j72,A.j7_,A.j70,A.j6Y,A.j74,A.j75,A.j76])
v(B.dV,[A.qoL,A.j71])
v(B.ac,[A.ffA,A.ffz])
w(A.e5s,A.ffA)
w(A.ox,B.dG)
w(A.oh,A.ffz)
x(A.ffz,B.bL)
x(A.ffA,B.bL)})()
B.ci(b.typeUniverse,JSON.parse('{"RO":{"at":[]},"ox":{"dG":[],"h2":[]}}'))
var y=(function rtii(){var x=B.N
return{_:x("uv"),b:x("n<V<o>>"),g:x("n<p>"),v:x("n<eW>"),K:x("n<ar>"),U:x("n<ow>"),e:x("n<+(p,p,p,p)>"),s:x("n<m>"),n:x("n<o>"),m:x("n<RO?>"),H:x("V<o>"),i:x("iO"),z:x("+(F,o6?,o)"),S:x("+(p,p,p,p)"),Q:x("tJ")}})();(function constants(){var x=a.makeConstList
D.vK=new A.RO(2,"bevel")
D.cX=new A.RO(0,"round")
D.KR=new B.ba([0,0,0,0])
D.eHo=x([C.k8,C.dT,F.Pi,F.rx],y.g)
D.qL=new A.RO(1,"continuous")
D.ab5=new A.RO(3,"notch")
D.ab6=new A.RO(4,"step")
D.atC=new A.RO(5,"concave")
D.a5j=x([D.cX,D.qL,D.vK,D.ab5,D.ab6,D.atC],B.N("n<RO>"))
D.fm6=new B.p(0.72,0)
D.fmU=new B.p(0.44,0)
D.bfk=new B.p(0.22,0.22)
D.fW4=new B.ba([C.k8,D.fm6,D.fmU,D.bfk])
D.fkp=new B.p(0,0.44)
D.fkW=new B.p(0,0.72)
D.fW5=new B.ba([D.bfk,D.fkp,D.fkW,C.dT])
D.ePq=x([D.fW4,D.fW5],y.e)
D.eZK=x([C.dT,F.Pi,F.rx,C.k8],y.g)
D.yY=new A.oh(D.cX,4,8,12,16,28,null,null)
D.bo_=new B.ba([1,1,1,1])
D.fWl=new B.ba([C.J,C.J,C.J,C.J])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"vvJ","udg",()=>B.pj("RawCornerBorder paths"))})()};
(a=>{a["YO2N7CALqxPd2uTk5yE9aHmGbj4="]=a.current})($__dart_deferred_initializers__);