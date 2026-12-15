import { Controller } from "@hotwired/stimulus"

// 저장한 테마는 레이아웃 <head>의 스크립트가 페이지를 열 때 적용한다
export default class extends Controller {
  toggle() {
    const dark = document.documentElement.classList.toggle("dark")
    localStorage.setItem("theme", dark ? "dark" : "light")
  }
}
