class Shared.CenteredScrollingList extends Shared.BSScrollingList
{
   var EntriesA;
   var GetClipByIndex;
   var SetEntryText;
   var _filterer;
   var bDisableInput;
   var bMouseDrivenNav;
   var bPointerHighlight;
   var bRecenterSelection;
   var border;
   var dispatchEvent;
   var doSetSelectedIndex;
   var fListHeight;
   var iDividerIndex;
   var iListItemsShown;
   var iMaxItemsShown;
   var iMaxScrollPosition;
   var iMaxTextLength;
   var iNumTopHalfEntries;
   var iNumUnfilteredItems;
   var iPlatform;
   var iScrollPosition;
   var iSelectedIndex;
   static var PLATFORM_PC = 0;
   static var SCROLL_DURATION_MS = 120;
   var scrollTimer;
   var scrollStartedAt;
   var scrollRestY;
   var scrollOffset;

   function CenteredScrollingList()
   {
      super();
      this._filterer = new Shared.ListFilterer();
      this._filterer.addEventListener("filterChange", this, "onFilterChange");
      this.bRecenterSelection = false;
      this.iMaxTextLength = 256;
      this.iDividerIndex = -1;
      this.iNumUnfilteredItems = 0;
      this.bPointerHighlight = false;
   }

   function get filterer() { return this._filterer; }
   function set maxTextLength(aLength) { if (aLength > 3) this.iMaxTextLength = aLength; }
   function get numUnfilteredItems() { return this.iNumUnfilteredItems; }
   function get numTopHalfEntries() { return this.iNumTopHalfEntries; }

   function set numTopHalfEntries(aiNum) { this.iNumTopHalfEntries = aiNum; }

   function get centeredEntry()
   {
      var centerClip = this.GetClipByIndex(this.iNumTopHalfEntries);
      return (centerClip && centerClip.itemIndex != undefined) ? this.EntriesA[centerClip.itemIndex] : null;
   }

   function IsDivider(aEntry) { return aEntry.divider == true || aEntry.flag == 0; }

   function RestoreScrollPosition(aiNewPosition, abRecenterSelection)
   {
      this.iScrollPosition = Math.max(0, Math.min(aiNewPosition, this.iMaxScrollPosition));
      this.bRecenterSelection = abRecenterSelection;
   }

   function InvalidateData()
   {
      this.bPointerHighlight = false;
      this.filterer.filterArray = this.EntriesA;
      this.fListHeight = this.border._height;
      this.CalculateMaxScrollPosition();
      this.iScrollPosition = Math.min(this.iScrollPosition, this.iMaxScrollPosition);
      this.UpdateList();
   }

   function UpdateList()
   {
      this.finishScrollAnimation();
      var baseY = this.GetClipByIndex(0)._y;
      var currentY = 0;
      var entryIdx = this.filterer.ClampIndex(0);
      
      var shouldRecenter = (this.bRecenterSelection || this.iPlatform != Shared.CenteredScrollingList.PLATFORM_PC || this.bPointerHighlight) && !this.bNoSelectionMode;
      
      this.iDividerIndex = -1;
      this.iListItemsShown = 0;
      this.iNumUnfilteredItems = 0;

      for (var i = 0; i < this.EntriesA.length; i++) {
         if (this.IsDivider(this.EntriesA[i])) {
            this.iDividerIndex = i;
         }
      }

      if (shouldRecenter) {
         this.iSelectedIndex = -1;
      }

      var skipCount = Math.max(0, this.iScrollPosition - this.iNumTopHalfEntries);
      for (var s = 0; s < skipCount && entryIdx != undefined; s++) {
         entryIdx = this.filterer.GetNextFilterMatch(entryIdx);
      }

      var firstVisibleSlot = Math.max(0, this.iNumTopHalfEntries - this.iScrollPosition);

      for (var clipIdx = 0; clipIdx < this.iMaxItemsShown; clipIdx++) {
         var clip = this.GetClipByIndex(clipIdx);
         var isVisible = (clipIdx >= firstVisibleSlot) && (entryIdx != undefined) && (entryIdx < this.EntriesA.length);

         if (isVisible && currentY <= this.fListHeight) {
            var entry = this.EntriesA[entryIdx];
            
            clip.itemIndex = this.IsDivider(entry) ? undefined : entryIdx;
            clip.clipIndex = clipIdx;
            clip._visible = true;

            if (clipIdx == this.iNumTopHalfEntries && shouldRecenter) {
               this.iSelectedIndex = entryIdx;
            }

            this.SetEntry(clip, entry);

            entryIdx = this.filterer.GetNextFilterMatch(entryIdx);
            this.iNumUnfilteredItems++;
            this.iListItemsShown++;
         } else {
            clip._visible = false;
            clip.itemIndex = undefined;
            clip.clipIndex = undefined;
         }
         
         clip._y = baseY + currentY;
         currentY += clip._height;
      }

      if (this.bMouseDrivenNav && !shouldRecenter && !this.bNoSelectionMode) {
         var hoveredItem = this.GetItemUnderMouse();
         if (hoveredItem != null) {
            this.doSetSelectedIndex(hoveredItem.itemIndex, 0);
         }
      }
      
      this.bRecenterSelection = false;
   }

   function SetEntry(aEntryClip, aEntryObject)
   {
      if (!aEntryClip) return;
      
      if (aEntryClip.textField != undefined) {
         aEntryClip.textField.textColor = 0xFFFFFF;
      }
      
      var isDivider = this.IsDivider(aEntryObject);
      aEntryClip.gotoAndStop(isDivider ? "Divider" : "Normal");
      
      var dist = Math.abs(aEntryClip.clipIndex - this.iNumTopHalfEntries);

      var isSelected = (aEntryObject == this.EntriesA[this.iSelectedIndex]);
      
      if (this.bIsInactive) {
         isSelected = false;
      }

      if (this.iPlatform == Shared.CenteredScrollingList.PLATFORM_PC) {
         var isSelected = (aEntryObject == this.EntriesA[this.iSelectedIndex]);
         aEntryClip._alpha = isSelected ? 100 : 60;
      } else {
         var dist = Math.abs(aEntryClip.clipIndex - this.iNumTopHalfEntries);
         if (this.bIsInactive) {
            aEntryClip._alpha = 60;
         } else {
            aEntryClip._alpha = (dist == 0) ? 100 : Math.max(20, 60 - dist * 10);
         }
      }
      
      this.SetEntryText(aEntryClip, aEntryObject);
   }

   function moveCenteredSelection(direction, mouseDriven)
   {
      this.bPointerHighlight = true;
      this.bMouseDrivenNav = mouseDriven == true;
      var nextScroll = this.iScrollPosition + direction;
      if (direction == 0 || nextScroll < 0 || nextScroll > this.iMaxScrollPosition)
         return false;

      // Remember where retained entries were drawn, including any in-flight motion.
      var oldPositions = {};
      var oldY = this._y;
      for (var i = 0; i < this.iMaxItemsShown; i++) {
         var clip = this.GetClipByIndex(i);
         if (clip && clip._visible && clip.itemIndex != undefined)
            oldPositions[clip.itemIndex] = oldY + clip._y;
      }

      this.iScrollPosition = nextScroll;
      this.UpdateList();

      // Retarget from the new center row's previous position, or the nearest retained row at a clipped edge.
      var anchor = this.GetClipByIndex(this.iNumTopHalfEntries);
      if (anchor == undefined || oldPositions[anchor.itemIndex] == undefined) {
         var adjacentSlot = this.iNumTopHalfEntries - direction;
         anchor = this.GetClipByIndex(adjacentSlot);
      }
      if (anchor == undefined || oldPositions[anchor.itemIndex] == undefined)
         return false;

      this.scrollRestY = this._y;
      this.scrollOffset = oldPositions[anchor.itemIndex] - (this.scrollRestY + anchor._y);
      if (Math.abs(this.scrollOffset) < 0.5)
         return false;

      this._y = this.scrollRestY + this.scrollOffset;
      this.scrollStartedAt = getTimer();
      this.scrollTimer = setInterval(this, "updateScrollAnimation", 16);
      return true;
   }

   function updateScrollAnimation()
   {
      var progress = (getTimer() - this.scrollStartedAt) / Shared.CenteredScrollingList.SCROLL_DURATION_MS;
      if (progress >= 1) {
         this.finishScrollAnimation();
         return;
      }
      var remaining = 1 - progress;
      this._y = this.scrollRestY + this.scrollOffset * remaining * remaining;
   }

   function finishScrollAnimation()
   {
      if (this.scrollTimer != undefined) {
         clearInterval(this.scrollTimer);
         this.scrollTimer = undefined;
         this._y = this.scrollRestY;
      }
   }

   function onUnload()
   {
      this.finishScrollAnimation();
   }

   function _moveSelection(direction, eventType)
   {
      var oldScroll = this.iScrollPosition;
      var animated = this.moveCenteredSelection(direction);
      if (oldScroll != this.iScrollPosition)
         this.dispatchEvent({type: eventType, index: this.iSelectedIndex, scrollChanged: true, animated: animated});
   }

   function moveSelectionUp() { this._moveSelection(-1, "listMovedUp"); }

   function moveSelectionDown() { this._moveSelection(1, "listMovedDown"); }

   function onMouseMove()
   {
      this.bMouseDrivenNav = true;
      this.bPointerHighlight = false;

      var item = this.GetItemUnderMouse();
      if (item) {
         this.doSetSelectedIndex(item.itemIndex, 0);
      }
   }
   function onMouseDown()
   {
      if (this.bDisableInput) return;

      this.bMouseDrivenNav = true;
      this.bPointerHighlight = false;

      var item = this.GetItemUnderMouse();
      if (item) {
         this.doSetSelectedIndex(item.itemIndex, 0);
      }
   }
   function onMouseWheel(delta)
   {
      if (!this.bDisableInput && this.hitTest(_root._xmouse, _root._ymouse, true))
         this.scrollCenteredListWithWheel(delta);
   }

   function scrollCenteredListWithWheel(delta)
   {
      if (delta == 0)
         return;

      var oldSelection = this.iSelectedIndex;
      this.moveCenteredSelection(delta > 0 ? -1 : 1, true);
      if (this.iSelectedIndex != oldSelection && this.iSelectedIndex != -1)
         this.dispatchEvent({type: "selectionChange", index: this.iSelectedIndex, keyboardOrMouse: 0});
   }

   function GetItemUnderMouse()
   {
      for (var i = 0; i < this.iMaxItemsShown; i++) {
         var clip = this.GetClipByIndex(i);
         if (clip && clip._visible && clip.itemIndex != undefined && clip.hitTest(_root._xmouse, _root._ymouse, true))
            return clip;
      }
      return null;
   }

   function CalculateMaxScrollPosition()
   {
      var count = 0;
      var idx = this.filterer.ClampIndex(0);
      while (idx != undefined) {
         count++;
         idx = this.filterer.GetNextFilterMatch(idx);
      }
      this.iMaxScrollPosition = Math.max(0, count - 1);
   }

   function onFilterChange()
   {
      this.iSelectedIndex = this.filterer.ClampIndex(this.iSelectedIndex);
      this.CalculateMaxScrollPosition();
      this.UpdateList();
   }

   function doSetSelectedIndex(aiNewIndex, aiKeyboardOrMouse)
   {
      if (this.bPointerHighlight && aiKeyboardOrMouse == 0) return;

      if (!this.bDisableSelection && aiNewIndex != this.iSelectedIndex) {
         this.iSelectedIndex = aiNewIndex;
         for (var i = 0; i < this.iMaxItemsShown; i++) {
            var clip = this.GetClipByIndex(i);
            if (clip && clip.itemIndex != undefined) {
               this.SetEntry(clip, this.EntriesA[clip.itemIndex]);
            }
         }
         this.dispatchEvent({type: "selectionChange", index: this.iSelectedIndex, keyboardOrMouse: aiKeyboardOrMouse});
      }
   }

   function onItemPress(aiKeyboardOrMouse)
   {
      this.finishScrollAnimation();
      if (aiKeyboardOrMouse == undefined) 
      {
         var centerClip = this.GetClipByIndex(this.iNumTopHalfEntries);
         var centerIndex = (centerClip != undefined) ? centerClip.itemIndex : undefined;

         if (!this.bDisableInput && !this.bDisableSelection && centerIndex != undefined)
         {
            if (!this.bPointerHighlight || this.iSelectedIndex != centerIndex)
            {
               this.bPointerHighlight = true;
               this.bMouseDrivenNav = false;
               this.iSelectedIndex = centerIndex;
               
               this.UpdateList(); 
            }

            this.dispatchEvent({
               type: "itemPress",
               index: this.iSelectedIndex,
               entry: this.EntriesA[this.iSelectedIndex],
               keyboardOrMouse: aiKeyboardOrMouse
            });
         }
         else if (!this.bDisableInput)
         {
            this.dispatchEvent({type: "listPress"});
         }
      }
      else 
      {
         super.onItemPress(aiKeyboardOrMouse);
      }
   }

   /* @extension */
   function setInteractive(abInteractive:Boolean) {
      this.bDisableInput = !abInteractive;
      this.disableSelection = !abInteractive;
   }
}
