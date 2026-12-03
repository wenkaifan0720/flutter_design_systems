((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,G,I,F,E,A={
kUj(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dz([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
lyO(d,e,f){var x
A:{if(D.bF===d||D.mu===d){x=e-f
break A}if(D.qe===d){x=e-0.5857864376269049*f
break A}if(D.a5I===d||D.a5J===d){x=e
break A}if(D.a5K===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
ksg(d,e){var x,w=B.me(d,e,0.3333333333333333)
w.toString
x=B.me(d,e,0.6666666666666666)
x.toString
return new B.dz([d,w,x,e])},
kRL(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dz([v,new B.t(s+t*m,u+w*m),new B.t(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
krH(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.kRL(new A.jxn(),new A.jxo(),2)
case 5:return A.kRL(new A.jxp(),new A.jxq(),2)
case 1:return D.dt5
case 2:return B.a([A.ksg(C.kp,C.dk)],y.e)
case 3:return B.a([A.ksg(C.kp,G.wy),A.ksg(G.wy,C.dk)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.d4(x)))
v=new A.jxr()
u=B.a([C.kp],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.t(v.$2(1-(t-1)/x,e),r))
u.push(new B.t(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.me(s,p,0.3333333333333333)
o.toString
n=B.me(s,p,0.6666666666666666)
n.toString
x.push(new B.dz([s,o,n,p]))}return x}},
lEx(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aM(d,y.S)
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
g=new B.t((i+t)/2,(h+s)/2)
C.e.lf(f,w)
C.e.XO(f,w,B.a([new B.dz([p,new B.t(r,l),new B.t(i,h),g]),new B.dz([g,new B.t(t,s),new B.t(k,j),m])],x))}return f},
kUB(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ej(8,D.e4x,!1,y.S)
for(x=y.e,w=J.cy(d),v=0;v<6;++v){u=D.OX[v]
t=w.t(d,u.a)
if(t===0)continue
s=A.lEx(A.krH(u,e,f))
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
r.push(new B.dz([new B.t(o.a+m.a*t,o.b+m.b*t),new B.t(l.a+k.a*t,l.b+k.b*t),new B.t(j.a+i.a*t,j.b+i.b*t),new B.t(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
jAp(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.OX[x]===d?1:0)
return w},
ksf(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cy(d),w=J.cy(e),v=0;v<x.gag(d);++v)u.push(x.t(d,v)+(w.t(e,v)-x.t(d,v))*f)
return u},
a0o(d){var x,w,v
for(x=J.cy(d),w=0,v=1;v<x.gag(d);++v)if(x.t(d,v)>x.t(d,w))w=v
return D.OX[w]},
dxm(d){var x,w,v,u=A.a0o(d).a
for(x=J.cy(d),w=0;w<x.gag(d);++w){v=x.t(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
pe(d,e,f,g,h){var x=null
return new A.k8(h,x,d,f,e?D.aOw:D.zl,x,x,x,0,g)},
J8(d){var x,w,v,u=null
A:{if(d instanceof A.k8){x=d
break A}if(d instanceof B.ca){w=d.a
v=d.b
x=A.pe(v,!1,u,w,D.bF)
break A}if(d instanceof I.o3){w=d.a
v=d.b
x=A.pe(v,!1,u,w,D.mu)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.pe(v,!1,u,w,D.qe)
break A}if(d instanceof B.jj){w=d.a
x=A.pe(C.bp,!0,u,w,D.bF)
break A}x=u
break A}return x},
kJt(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.ksf(d.ga68(),e.ga68(),f)
if(d.gakr()||e.gakr()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.ksf(d.apI(v),e.apI(v),f))
u=C.e.cQ(w,new A.eGk())
t=B.ev(d.a,e.a,f)
s=A.a0o(x)
r=A.a0o(w[0])
q=A.a0o(w[1])
p=A.a0o(w[2])
o=A.a0o(w[3])
n=B.nT(d.d,e.d,f)
n.toString
m=A.kUj(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.b6(l,e.e,f)
else l=f<0.5?l:e.e
k=A.dxm(x)
if(u)w=null
j=B.mK(d.x,e.x,f)
i=B.b6(d.y,e.y,f)
i.toString
return new A.k8(s,new A.cho(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.ev(d.a,e.a,f)
t=A.a0o(x)
s=B.nT(d.d,e.d,f)
s.toString
r=A.kUj(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.b6(q,e.e,f)
else q=f<0.5?q:e.e
p=A.dxm(x)
o=B.mK(d.x,e.x,f)
n=B.b6(d.y,e.y,f)
n.toString
return new A.k8(t,null,s,q,r,p,null,o,n,w)},
ljK(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bJ(d[x],e[x]))return!1
return!0},
Gl:function Gl(d,e){this.a=d
this.b=e},
jxn:function jxn(){},
jxo:function jxo(){},
jxp:function jxp(){},
jxq:function jxq(){},
jxr:function jxr(){},
cho:function cho(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eGt:function eGt(){},
k8:function k8(d,e,f,g,h,i,j,k,l,m){var _=this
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
eGp:function eGp(){},
eGk:function eGk(){},
eGo:function eGo(){},
eGl:function eGl(d,e){this.a=d
this.b=e},
eGn:function eGn(d,e,f){this.a=d
this.b=e
this.c=f},
eGm:function eGm(d,e){this.a=d
this.b=e},
eGj:function eGj(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eGq:function eGq(){},
jg:function jg(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
eGr:function eGr(d){this.a=d},
eGs:function eGs(){},
d2B:function d2B(){},
d2C:function d2C(){}},D
J=c[1]
B=c[0]
C=c[2]
H=c[322]
G=c[795]
I=c[320]
F=c[334]
E=c[329]
A=a.updateHolder(c[297],A)
D=c[626]
A.Gl.prototype={
a7(){return"RawCornerStyle."+this.b}}
A.cho.prototype={
gamH(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb_(d){return C.e.cQ(this.gamH(),new A.eGt())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.cho&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga2(d){var x=this
return B.aE(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kL(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.B("topStart",t.a),new B.B("topEnd",t.b),new B.B("bottomStart",t.c),new B.B("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.e.aT(s,", ")+")"},
I(d){return this.kL()}}
A.k8.prototype={
gxD(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
ga68(){var x=this.r
return x==null?A.jAp(this.b):x},
gakr(){if(this.w==null){var x=this.c
x=x==null?null:x.gb_(0)
x=x===!1}else x=!0
return x},
apI(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gamH()[d]
if(w!=null)return A.jAp(w)
return this.ga68()},
ga48(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.bF){w=x.c
w=w==null?null:C.e.cQ(w.gamH(),new A.eGp())
w=w!==!1}return w},
au6(d,e){var x=this,w=x.x
return new A.k8(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.G:w).D(0,d),Math.max(x.y,e),x.a)},
pj(d){return this.au6(d,0)},
gez(){var x=this.a.ghd()
return new B.L(x,x,x,x)},
aa(d){var x,w=this,v=w.a.aa(d),u=w.d.bc(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bc(0,d)
return new A.k8(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
a7x(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.zl
return new A.k8(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
aS(d){var x=null
return this.a7x(x,x,x,d,x)},
ir(d){var x=null
return this.a7x(d,x,x,x,x)},
arF(d,e){return this.a7x(d,e,null,null,null)},
iS(d,e){var x=A.J8(d)
if(x!=null)return A.kJt(x,this,e)
return this.pZ(d,e)},
j_(d,e){var x=A.J8(d)
if(x!=null)return A.kJt(this,x,e)
return this.q_(d,e)},
aSR(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.Y(a4),a1=d.x,a2=a1==null?null:a1.Y(a4)
if(a2==null)a2=C.G
x=a3.aV(-a5)
w=new A.eGo()
v=new A.eGm(new A.eGl(d,w),new A.eGn(d,Math.max(x.gbv()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.J
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gakr()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.apI(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ej(4,d.ga68(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].pB(0,C.ai)
o=g[1].pB(0,C.ai)
f=g[2].pB(0,C.ai)
e=B.qh(x,g[3].pB(0,C.ai),f,a1,o).DS()
return new B.bx(x,B.a([new B.ax(e.e,e.f),new B.ax(e.r,e.w),new B.ax(e.x,e.y),new B.ax(e.z,e.Q)],y.K),m)},
Un(d,e,f){var x=this.aSR(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qh(x.a,w[3],t,v,u)},
bXF(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.t(e,d),new B.t(a0,d),new B.t(a0,a1),new B.t(e,a1)],y.g)
a1=$.H()
e=B.a([],y.v)
x=new B.aq(a1.r,C.T,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.eGj(a2,v,s,r)
p=q.$1(C.kp)
u=p.a
t=p.b
if(v===0){u=new B.bN(u,t)
e.push(u)
t=x.f
if(t!=null)u.bH(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.aD(u,t)
e.push(u)
t=x.f
if(t!=null)u.bH(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.krH(a1,s,r):A.kUB(w,s,r)
else{n=a5[v]
o=A.dxm(n)==null?A.krH(A.a0o(n),s,r):A.kUB(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.K)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.qF(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bH(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.S(new B.dL())
return x},
x5(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga48()){x=new B.aq($.H().r,C.T,null,null,B.a([],y.v))
x.S(new B.fb(p.Un(d,e,f)))
return x}x=$.l3P()
B.iO(p)
w=x.a.get(p)
if(w==null){w=B.ap(y.z,y.i)
x.Z(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bx(new B.z(v,t),e,f)
r=w.t(0,s)
if(r==null){if(w.gag(w)>=8)w.bP(0)
q=p.aSR(new B.F(0,0,0+v,0+t),e,f)
r=p.bXF(q.a,q.b,q.c)
w.Z(0,s,r)}return r.cm(new B.t(x,u))},
cb(d,e){return this.x5(d,e,0)},
hr(d){return this.cb(d,null)},
hb(d,e){return this.x5(d,e,this.a.ghd())},
mK(d){return this.hb(d,null)},
gnj(){return!0},
l4(d,e,f,g){if(this.ga48())d.cO(this.Un(e,g,0),f)
else d.ai(this.x5(e,g,0),f)},
rK(d,e,f){return this.l4(d,e,f,null)},
eY(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aQ)return
x=t.b
if(x===0){if(u.ga48())d.cO(u.Un(e,f,0),t.jX())
else d.ai(u.x5(e,f,0),t.jX())
return}if(u.ga48()){x=u.Un(e,f,-t.gt0())
w=u.Un(e,f,t.ghd())
$.H()
v=B.J()
v.r=t.a.gu()
d.v9(x,w,v)
return}d.ai(u.x5(e,f,-(x*t.d)/2),t.jX())},
U(d,e){return this.eY(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.k8&&e.a.i(0,x.a)&&e.b===x.b&&J.y(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bJ(e.r,x.r)&&A.ljK(e.w,x.w)&&J.y(e.x,x.x)&&e.y===x.y},
ga2(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cC(v)
x=w.w
if(x==null)x=null
else x=B.cC(new B.nY(x,new A.eGq(),B.aF(x).k("nY<1,W?>")))
return B.aE(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gxD())x="full"
else{w=u.d
x=t.length===0?w.I(0):w.I(0)+", full at "+C.e.aT(t,", ")}t=u.c
v=t==null||t.gb_(0)?"":" "+t.kL()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.I(0)+")"}}
A.jg.prototype={
hD(d){var x,w=this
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
aZn(d,e){var x,w,v,u=this,t=null,s=d===E.b1
if(s||d===E.aS)x=C.bp
else{x=u.hD(d)
x=B.eS(new B.ax(x,x))}w=s?D.aOw:D.zl
v=s?u.r:t
return new A.k8(u.a,t,x,v,w,u.w,t,t,0,e)},
Ct(d){return this.aZn(d,C.o)},
aqq(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.aS
x=d.b
if(x==null)x=E.aS
w=d.c
if(w==null)w=E.aS
v=d.d
if(v==null)v=E.aS
if(i===x&&x===w&&w===v)return k.aZn(i,e)
u=new A.eGr(k)
t=new A.eGs()
s=C.e.m(B.a([i,x,w,v],y.U),E.b1)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.k8(k.a,j,new H.hQ(r,q,p,u),l,new B.dz([o,n,m,t]),k.w,j,j,0,e)},
nC(d){return this.aqq(d,C.o)},
pt(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.jg(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
FL(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.jg(v,u,t,s,r,q,x.r,w)},
b_p(d){var x=null
return this.FL(x,d,x,x,x,x)},
b_A(d){var x=null
return this.FL(x,x,x,x,d,x)},
b_w(d){var x=null
return this.FL(x,x,x,d,x,x)},
b_u(d){var x=null
return this.FL(x,x,d,x,x,x)},
b_o(d){var x=null
return this.FL(d,x,x,x,x,x)},
b_C(d){var x=null
return this.FL(x,x,x,x,x,d)},
a7A(d,e,f,g,h){return this.FL(d,e,f,g,h,null)},
Wz(d,e,f,g){return this.FL(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.jg&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bJ(e.w,w.w)
else x=!0
return x},
ga2(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cC(w)
return B.aE(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.d2B.prototype={}
A.d2C.prototype={}
var z=a.updateTypes(["A(Gl?)","ax(jF)","q(jF)"])
A.jxn.prototype={
$1(d){return new B.t(1-Math.sin(d),1-Math.cos(d))},
$S:232}
A.jxo.prototype={
$1(d){return new B.t(-Math.cos(d),Math.sin(d))},
$S:232}
A.jxp.prototype={
$1(d){return new B.t(Math.cos(d),Math.sin(d))},
$S:232}
A.jxq.prototype={
$1(d){return new B.t(-Math.sin(d),Math.cos(d))},
$S:232}
A.jxr.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cC(e*d)/e},
$S:11}
A.eGt.prototype={
$1(d){return d==null},
$S:z+0}
A.eGp.prototype={
$1(d){return d==null||d===D.bF},
$S:z+0}
A.eGk.prototype={
$1(d){return A.dxm(d)==null},
$S:1461}
A.eGo.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cy(d),w=0,v=0;v<6;++v){u=D.OX[v]
t=x.t(d,u.a)
if(t!==0)w+=t*A.lyO(u,e,f)}return w},
$S:452}
A.eGl.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:452}
A.eGn.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eU(this.c.$3(d,x,e)),0))},
$S:1463}
A.eGm.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ax(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.K(g,0,1)
if(g===0)return w
x=this.b
x=B.am2(w,new B.ax(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1464}
A.eGj.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aN(0,D.dyN[w].bc(0,d.a*x.c)).aN(0,D.do9[w].bc(0,d.b*x.d))},
$S:274}
A.eGq.prototype={
$1(d){return d},
$S:548}
A.eGr.prototype={
$1(d){var x
if(d===E.aS||d===E.b1)x=C.ai
else{x=this.a.hD(d)
x=new B.ax(x,x)}return x},
$S:z+1}
A.eGs.prototype={
$1(d){return d===E.b1?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Gl,B.f4)
v(B.cT,[A.jxn,A.jxo,A.jxp,A.jxq,A.eGt,A.eGp,A.eGk,A.eGo,A.eGl,A.eGm,A.eGj,A.eGq,A.eGr,A.eGs])
v(B.dr,[A.jxr,A.eGn])
v(B.W,[A.d2C,A.d2B])
w(A.cho,A.d2C)
w(A.k8,B.cw)
w(A.jg,A.d2B)
x(A.d2B,B.bj)
x(A.d2C,B.bj)})()
B.cj(b.typeUniverse,JSON.parse('{"k8":{"cw":[],"e2":[]}}'))
var y=(function rtii(){var x=B.I
return{_:x("nE"),b:x("p<U<q>>"),g:x("p<t>"),v:x("p<e5>"),K:x("p<ax>"),U:x("p<jF>"),e:x("p<+(t,t,t,t)>"),s:x("p<n>"),n:x("p<q>"),m:x("p<Gl?>"),H:x("U<q>"),i:x("iY"),z:x("+(z,kR?,q)"),S:x("+(t,t,t,t)")}})();(function constants(){var x=a.makeConstList
D.qe=new A.Gl(2,"bevel")
D.bF=new A.Gl(0,"round")
D.zl=new B.dz([0,0,0,0])
D.do9=x([C.kp,C.dk,F.Hk,F.mr],y.g)
D.mu=new A.Gl(1,"continuous")
D.a5I=new A.Gl(3,"notch")
D.a5J=new A.Gl(4,"step")
D.a5K=new A.Gl(5,"concave")
D.OX=x([D.bF,D.mu,D.qe,D.a5I,D.a5J,D.a5K],B.I("p<Gl>"))
D.dPy=new B.t(0.72,0)
D.dPX=new B.t(0.44,0)
D.aIQ=new B.t(0.22,0.22)
D.e4r=new B.dz([C.kp,D.dPy,D.dPX,D.aIQ])
D.dOH=new B.t(0,0.44)
D.dP_=new B.t(0,0.72)
D.e4s=new B.dz([D.aIQ,D.dOH,D.dP_,C.dk])
D.dt5=x([D.e4r,D.e4s],y.e)
D.dyN=x([C.dk,F.Hk,F.mr,C.kp],y.g)
D.qd=new A.jg(D.bF,4,8,12,16,28,null,null)
D.aOw=new B.dz([1,1,1,1])
D.e4x=new B.dz([C.N,C.N,C.N,C.N])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"lZu","l3P",()=>B.kH("RawCornerBorder paths",B.I("f7<+(z,kR?,q),iY>")))})()};
(a=>{a["gsgm7mkv6DHJNNbcGNh4J1zWhRI="]=a.current})($__dart_deferred_initializers__);